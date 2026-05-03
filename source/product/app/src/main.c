#include "stm32f10x.h"

static void StartTestByLib(void);

int main(void) {
    StartTestByLib();
    while (1) {
    }
    return 0;
}

static void StartTestByLib(void) {
    RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOC, ENABLE);
    GPIO_InitTypeDef gpioCcfg;
    gpioCcfg.GPIO_Pin = GPIO_Pin_13;
    gpioCcfg.GPIO_Speed = GPIO_Speed_2MHz;
    gpioCcfg.GPIO_Mode = GPIO_Mode_Out_OD;
    GPIO_Init(GPIOC, &gpioCcfg);
    for (;;) {
        GPIO_SetBits(GPIOC, GPIO_Pin_13);
        for (uint32_t i = 0; i < 1000000; i++) {
        }
        GPIO_ResetBits(GPIOC, GPIO_Pin_13);
        for (uint32_t i = 0; i < 1000000; i++) {
        }
    }
}
