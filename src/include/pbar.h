#define PBAR_TYPE_SLIDE_EQUAL 0x01 // |=====>42%
#define PBAR_TYPE_SLIDE_HASH  0x02 // |######42%
#define PBAR_TYPE_SLIDE_BLOCK 0x03 // Same as SLIDE_HASH with solid blocks (inverse video)
#define PBAR_TYPE_FRAME       0x04 // [######.......]42%
#define PBAR_TYPE_SPINNER     0x05 // / 42% (rotating char)
#define PBAR_TYPE_SPEED       0x06 // [########............]42%    12kb/sec, see pbarSetSpeed

struct pbar *pbarInit(unsigned char pbartype);
void pbarEnd(struct pbar *ptr);
void pbarRun(unsigned char step, struct pbar *ptr);
void pbarSetSpeed(unsigned int speed, struct pbar *ptr); // speed in kb/sec, only for PBAR_TYPE_SPEED

struct pbar {
    unsigned char type;
    unsigned char step;
    unsigned char posx;
    unsigned int number_of_values_needed_for_inc_progress_bar; // 16 bits
    unsigned int counter;
    unsigned int inc_value;
    unsigned char current_percentage;
};
