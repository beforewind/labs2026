#include <stdint.h>
#include <unistd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "spi_lite.h"
#include "printf.h"
#include "timer.h"

void LogHex(void *Data,int Len);

//-----------------------------------------------------------------
// main
//-----------------------------------------------------------------
int main(int argc, char *argv[])
{
    int i;
    unsigned char Buf[256];
    int Id = 0;
    unsigned long start;
    unsigned long end1,end2;
    unsigned long instret_start,instret_end1,instret_end2;
    start = cycle_now();
    end1 = cycle_now();
    instret_start = instret_now();
    instret_end1 = instret_now();
    printf("helloworld!\n");
#if 0
    end2 = cycle_now();
    instret_end2 = instret_now();
    printf("start cycle: %ld\n", start);
    printf("end1 cycle: %ld\n", end1);
    printf("end2 cycle: %ld\n", end2);
    printf("instret 1,2,3: %ld, %ld, %ld\n", instret_start, instret_end1, instret_end2);
    printf("elapsed cycles of cycle_now: %ld,   printf:%ld\n", end1 - start, end2 - end1);
    printf("elapsed instructions of instret_now: %ld,  printf:%ld\n", instret_end1 - instret_start, instret_end2 - instret_end1);
#endif

#if 0
    printf("Spi read test\n");
    memset(Buf,0x55,sizeof(Buf));
    spi_cs(0);
// read SPI flash device id
    spi_sendrecv(0x9f);
// Read and toss first byte which was received while the command was
// being shifted out
    spi_readblock(Buf,1);
    spi_readblock(Buf,3);
    spi_cs(1);
    printf("SPI flash JEDEC device ID:");
    for(i = 0; i < 3; i++) {
       Id <<= 8;
       Id += Buf[i];
       printf(" 0x%02x",Buf[i]);
    }
    printf("\n");

    switch(Id) {
       case 0x202018:
          printf("M25P128 SPI flash confirmed\n");
          break;

       case 0x202014:
          printf("M25P80 SPI flash confirmed\n");
          break;

       default:
          printf("Unknown JEDEC ID\n");
          break;
    }

    printf("\nReading first 256 bytes of flash...");
    spi_cs(0);
    spi_sendrecv(0x03);
    spi_sendrecv(0);
    spi_sendrecv(0);
    spi_sendrecv(0);
    spi_readblock(Buf,1);
    spi_readblock(Buf,sizeof(Buf));
    spi_cs(1);

    printf("\n");
    LogHex(Buf,sizeof(Buf));
#endif

    return 0;
}

void LogHex(void *Data,int Len)
{
   int i;
   uint8_t *cp = (uint8_t *) Data;

   for(i = 0; i < Len; i++) {
      if(i != 0 && (i & 0xf) == 0) {
         printf("\n");
      }
      else if(i != 0) {
         printf(" ");
      }
      printf("%02x",cp[i]);
   }
   if(((i - 1) & 0xf) != 0) {
      printf("\n");
   }
}

