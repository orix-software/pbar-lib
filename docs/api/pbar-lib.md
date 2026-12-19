# pbar lib

## Getting started

You can download .tgz into "libs" folder for example

oricproject/$ mkdir libs
oricproject/$ cd libs && curl http://repo.orix.oric.org/dists/2023.1/tgz/6502/pbar-lib.tgz
oricproject/$tar xvfz http://repo.orix.oric.org/dists/2023.1/tgz/6502/pbar-lib.tgz

And build your program

cl65 -ttelestrat myprogram.c libs/lib8/pbar.lib -o pbar

## Types of progress bar

| Constant | Value | Display |
| --- | --- | --- |
| `PBAR_TYPE_SLIDE_EQUAL` | 1 | `\|=====>42%` |
| `PBAR_TYPE_SLIDE_HASH` | 2 | `\|######42%` |
| `PBAR_TYPE_SLIDE_BLOCK` | 3 | same as `SLIDE_HASH`, with solid blocks (inverse video) |
| `PBAR_TYPE_FRAME` | 4 | `[######.......]42%` |
| `PBAR_TYPE_SPINNER` | 5 | `/ 42%` (rotating char) |
| `PBAR_TYPE_SPEED` | 6 | `[########............]42%    12kb/sec` |

An unknown type is displayed as `PBAR_TYPE_SLIDE_EQUAL`. `pbarInit` returns NULL if there is no memory left.

### Speed (PBAR_TYPE_SPEED)

The program computes its speed and gives it with `void pbarSetSpeed(unsigned int speed, struct pbar *ptr)`. It can be called at any time between `pbarInit` and `pbarEnd`, the last value stays displayed at the end. It does nothing for the other types.

```c
progressbar = pbarInit(PBAR_TYPE_SPEED);
// For each block received :
pbarRun(3, progressbar);
pbarSetSpeed(120, progressbar); // Displays 120kb/sec
```

In assembly, the speed is in RESB (16 bits), and the ptr of the pbar struct in A and X.

## Functions

### pbarInit

"struct pbar *pbarInit(unsigned char pbartype)" returns a pbar ptr struct (a malloc to the Orix kernel), arg is the type of the pbar (see the types above)

### pbarRun

"void pbarRun(unsigned char step, struct pbar *ptr)" displays the next percentage and the next char for the progressbar. Each type the pbarRun is "called, the bar add "3%" to the current percentage.

Step arg is not used yet. pbarRun must be called 34 times to have almost the complete bar. pbarEnd will displays 100%  and will free pbar struct.

### pbarEnd

"void pbarEnd(struct pbar *ptr);" finishes the bar and free the pbar ptr

### C example

```c
#include <stdio.h>
#include <stdlib.h>

#include "pbar.h"

int main() {
    struct pbar *progressbar;
    unsigned char i;
    unsigned int wait;

    progressbar = pbarInit(PBAR_TYPE_SLIDE_EQUAL);

    for (i=0;i<34;i++) {
        for (wait=0;wait<1000;wait++);
        pbarRun(3, progressbar);
    }

    pbarEnd(progressbar);
    return 0;
}
```

## information in ASM

A contains the type of the progressbar (PBAR_TYPE_*)

```ca65
lda         #PBAR_TYPE_SLIDE_EQUAL
jsr         pbarInit
```

; A and X contains the ptr of the pbar struct

start progressBar

```ca65
ldy         #3 ; Step not used yet, but for future, let's keep 3
lda         #<ptr_struct_progressbar ; (from pbarInit )
ldx         #>ptr_struct_progressbar ; (from pbarInit )

jsr         pbarRun
```

Displays 100% and free progressbar

```ca65
lda         #<ptr_struct_progressbar ; (from pbarInit )
ldx         #>ptr_struct_progressbar ; (from pbarInit )

jsr         pbarEnd
```
