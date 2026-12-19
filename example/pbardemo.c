// Demo of pbarlib : displays all types of progress bar
#include <stdio.h>
#include <conio.h>

#include "../src/include/pbar.h"

#define NB_STEPS 34   // Number of pbarRun calls needed to reach 99%
#define DELAY    1000 // Increase it to slow down the demo

// Same order as PBAR_TYPE_*
static const char *names[] = {
    "SLIDE_EQUAL",
    "SLIDE_HASH",
    "SLIDE_BLOCK",
    "FRAME",
    "SPINNER",
    "SPEED (simulated speed)"
};

static void delay(void) {
    unsigned int wait;

    for (wait=0;wait<DELAY;wait++);
}

static unsigned char show_bar(unsigned char type) {
    struct pbar *progressbar;
    unsigned char i;

    printf("%u. %s\n", type, names[type - PBAR_TYPE_SLIDE_EQUAL]);

    progressbar = pbarInit(type);
    if (progressbar == NULL) {
        printf("No memory left\n");
        return 1;
    }

    for (i=0;i<NB_STEPS;i++) {
        delay();
        pbarRun(3, progressbar);
        // Does nothing for the other types. A real program gives its measured speed
        pbarSetSpeed(95 + (i & 7) * 3, progressbar);
    }

    pbarEnd(progressbar); // Displays 100%, frees the bar and goes to the next line
    printf("\n");
    return 0;
}

int main() {
    unsigned char type;

    clrscr();
    printf("pbarlib demo\n\n");

    for (type=PBAR_TYPE_SLIDE_EQUAL;type<=PBAR_TYPE_SPEED;type++) {
        if (show_bar(type) != 0)
            return 1;
    }

    printf("Press a key to quit\n");
    cgetc();
    return 0;
}
