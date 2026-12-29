#include <errno.h>
#include <poll.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#include <sane/sane.h>
#include <sane/saneopts.h>

static int scan_button_option(SANE_Handle scanner)
{
    SANE_Word option_count = 0;
    if (sane_control_option(scanner, 0, SANE_ACTION_GET_VALUE, &option_count, NULL) != SANE_STATUS_GOOD)
        return -1;

    for (int index = 1; index < option_count; index++) {
        const SANE_Option_Descriptor *option = sane_get_option_descriptor(scanner, index);
        if (option && option->name && strcmp(option->name, SANE_NAME_SCAN) == 0 &&
            option->type == SANE_TYPE_BOOL && SANE_OPTION_IS_ACTIVE(option->cap))
            return index;
    }
    return -1;
}

static void send_event(const char *event)
{
    puts(event);
    fflush(stdout);
}

static int watch_button(SANE_Handle scanner, int button, bool *pressed)
{
    struct pollfd stop = {.fd = STDIN_FILENO, .events = POLLIN};
    bool armed = false;
    bool ready = false;

    for (;;) {
        // The parent closes stdin to hand the USB connection to scanimage.
        int activity = poll(&stop, 1, ready ? 80 : 0);
        if (activity > 0) return 0;
        if (activity < 0) {
            if (errno == EINTR) continue;
            return 1;
        }

        SANE_Word down = SANE_FALSE;
        SANE_Status status = sane_control_option(scanner, button, SANE_ACTION_GET_VALUE, &down, NULL);
        if (status != SANE_STATUS_GOOD) {
            printf("error: Read Scan button: %s\n", sane_strstatus(status));
            fflush(stdout);
            return 1;
        }
        if (!ready) {
            send_event("ready");
            ready = true;
        }
        if (armed && down) {
            *pressed = true;
            return 0;
        }
        if (!down) armed = true;
    }
}

int main(void)
{
    SANE_Status status = sane_init(NULL, NULL);
    if (status != SANE_STATUS_GOOD) {
        printf("error: SANE initialization: %s\n", sane_strstatus(status));
        return 1;
    }

    const SANE_Device **devices = NULL;
    status = sane_get_devices(&devices, SANE_TRUE);
    if (status != SANE_STATUS_GOOD || !devices || !devices[0]) {
        printf("error: %s\n", status == SANE_STATUS_GOOD ? "No ScanSnap detected" : sane_strstatus(status));
        sane_exit();
        return 1;
    }

    SANE_Handle scanner;
    status = sane_open(devices[0]->name, &scanner);
    if (status != SANE_STATUS_GOOD) {
        printf("error: Open ScanSnap: %s\n", sane_strstatus(status));
        sane_exit();
        return 1;
    }

    const int button = scan_button_option(scanner);
    bool pressed = false;
    int result = button >= 0 ? watch_button(scanner, button, &pressed) : 0;
    sane_close(scanner);
    sane_exit();
    if (button < 0) send_event("unsupported");
    if (pressed) send_event("pressed");
    return result;
}
