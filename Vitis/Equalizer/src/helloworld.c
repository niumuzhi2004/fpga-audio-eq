/******************************************************************************
* Copyright (C) 2023 Advanced Micro Devices, Inc. All Rights Reserved.
* SPDX-License-Identifier: MIT
******************************************************************************/
/*
 * helloworld.c: simple test application
 *
 * This application configures UART 16550 to baud rate 9600.
 * PS7 UART (Zynq) is not initialized by this application, since
 * bootrom/bsp configures it to baud rate 115200
 *
 * ------------------------------------------------
 * | UART TYPE   BAUD RATE                        |
 * ------------------------------------------------
 *   uartns550   9600
 *   uartlite    Configurable only in HW design
 *   ps7_uart    115200 (configured by bootrom/bsp)
 */

#include <stdio.h>
#include <stdint.h>
#include "coeff.h"
#include "platform.h"
#include "xparameters.h"
#include "xstatus.h"
#include "xuartlite.h"
#include "xil_printf.h"

int band_num = 13;
int h_length = 279;

#ifndef SDT
#define UARTLITE_DEVICE_ID	XPAR_UARTLITE_0_DEVICE_ID
#else
#define XUARTLITE_BASEADDRESS	XPAR_XUARTLITE_0_BASEADDR
#endif

#define TEST_BUFFER_SIZE 13*2


#ifndef SDT
int UartLitePolledExample(u16 DeviceId);
#else
int UartLitePolledExample(UINTPTR BaseAddress);
#endif

/************************** Variable Definitions *****************************/

XUartLite UartLite;		/* Instance of the UartLite Device */
u8 RecvBuffer[TEST_BUFFER_SIZE];	/* Buffer for Receiving Data */


int main()
{
    init_platform();

    int Status;
    unsigned int ReceivedCount = 0;
    int Index;

#ifndef	SDT
	Status = XUartLite_Initialize(&UartLite, UARTLITE_DEVICE_ID);
#else
	Status = XUartLite_Initialize(&UartLite, BaseAddress);
#endif
	if (Status != XST_SUCCESS) {
		return XST_FAILURE;
	}

	for (Index = 0; Index < TEST_BUFFER_SIZE; Index++) {
		RecvBuffer[Index] = 0;
	}

    volatile unsigned int *h_coeff = (unsigned int *) 0x10000;
    volatile unsigned int *wrAddr = (unsigned int *) 0x10000;

    for (int n = 0; n < band_num; n++) {
    	wrAddr = (unsigned int *) (0x10000 + 4*(n+2));
    	*wrAddr = 0x4000;
    }

    for (int i = 0; i < band_num; i++) {
		for (int j = 0; j < h_length; j++) {
			*h_coeff = h[i][j];
		}
	}

    unsigned short attenList[13];

    while (1) {
    	while (1) {
			ReceivedCount += XUartLite_Recv(&UartLite,
							RecvBuffer + ReceivedCount,
							TEST_BUFFER_SIZE - ReceivedCount);
			if (ReceivedCount == TEST_BUFFER_SIZE) {
				ReceivedCount = 0;
				break;
			}
		}

    	unsigned short *atten13 =  (unsigned short *) RecvBuffer;

    	for (int n = 0; n < band_num; n++) {
    		unsigned short val = atten13[n];
    		unsigned short atten = (val << 8) | (val >> 8);
    		attenList[n] = atten;
    		wrAddr = (unsigned int *) (0x10000 + 4*(n+2));
			*wrAddr = atten;
    	}
    }

    xil_printf("Finished\n");
    cleanup_platform();
    return 0;
}
