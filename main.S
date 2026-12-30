#include "shortcut.S"

#define	BFEXTR(rd,rs,b,s)\
	slli	rd,	rs,	32 - (b + s);\
	srli	rd,	rd,	32 - s

#define	REG_ALIAS_XOR_BITS	0x1000
#define	REG_ALIAS_SET_BITS	0x2000
#define	REG_ALIAS_CLR_BITS	0x3000

#define	GPIO_PIN_MIDI_TX	0
#define	GPIO_PIN_MIDI_RX	1
#define	UART_MIDI	0

.data

.text

.global	main

main:
.option norvc
	j	main_init
.option rvc

	.word 0xFFFFDED3
	.word 0x11010142
	.word 0x000001FF
	.word 0x00000000
	.word 0xAB123579

main_init:
main_init_pins:
	#define	resetsClr_t0	t0
	#define	resetBits_t1	t1
	li	resetsClr_t0,	RESETS_BASE + REG_ALIAS_CLR_BITS
	li	resetBits_t1,	(1 << RESETS_PADS_BANK0_BIT) | (1 << RESETS_IO_BANK0_BIT) | (1 << RESETS_UARTx_BIT(UART_MIDI)) | (1 << RESETS_USBCTRL_BIT)
	sw	resetBits_t1,	RESETS_RESET_OFFSET(resetsClr_t0)
	#undef	resetsClr_t0

	#define	resets_t0	t0
	li	resets_t0,	RESETS_BASE
0:
	lw	t2,	RESETS_RESET_DONE_OFFSET(resets_t0)
	and	t2,	t2,	resetBits_t1
	bne	t2,	resetBits_t1,	0b
	#undef	resetBits_t1
	#undef	resets_t0

	/* DROP t[0-2] */
main_init_oe_in:
	#define	sio_base_t0	t0
	li	sio_base_t0,	SIO_BASE
	li	t1,	(1 << GPIO_PIN_MIDI_TX)
	sw	t1,	GPIO_OE_SET_OFFSET(sio_base_t0)
	li	t1,	(1 << GPIO_PIN_MIDI_RX)
	sw	t1,	GPIO_IN_SET_OFFSET(sio_base_t0)
	#undef	sio_base_t0

	/* DROP t[01] */
main_init_io_fn:
	#define	io_bank0_t0	t0
	li	io_bank0_t0,	IO_BANK0_BASE
	li	t1,	2	// UART fn
	#define	PINIT(x)	sw	t1,	(IO_BANK0_GPIOx_CTRL(x))(io_bank0_t0)
	PINIT(GPIO_PIN_MIDI_TX)
	PINIT(GPIO_PIN_MIDI_RX)
	#undef	PINIT
	#undef	io_bank0_t0

	/* DROP t[01] */
main_init_gpio:
	#define	gpio_max_t2	t2
	#define	gpio_cur_j_t0	t0
	#define	PADCFG_SIZE	(PADS_BANK0_GPIOx_OFFSET(1) - PADS_BANK0_GPIOx_OFFSET(0))
	li	gpio_cur_j_t0,	(PADS_BANK0_BASE + REG_ALIAS_CLR_BITS)
	li	t1,	1 << PADS_BANK0_ISO_BIT
	addi	gpio_max_t2,	gpio_cur_j_t0,	PADCFG_SIZE * (32 - 1)
0:
	sw	t1,	(PADS_BANK0_GPIOx_OFFSET(0))(gpio_cur_j_t0)
	addi	gpio_cur_j_t0,	gpio_cur_j_t0,	PADCFG_SIZE
	blt	gpio_cur_j_t0,	gpio_max_t2,	0b
	#undef	PADCFG_SIZE
	#undef	gpio_max_t2
	#undef	gpio_cur_j_t0

	/* DROP t[0-2] */

// | ni'o la'o zoi. main_init_uart .zoi. jai rinka lo nu lo me'oi .UART. minji cu bredi lo ka benji fi ce'u fe lo te gerna be la'oi .MIDI.
main_init_uart:
	#define	uart_t0	t0
	li	uart_t0,	UARTx_BASE(UART_MIDI)
main_init_uart_clk:
main_init_uart_fifo:
	li	t1,	(0b11 << UARTLCR_H_WLEN_BIT) | (1 << UARTLCR_H_FEN_BIT)	// .i la .varik. cu jinvi le du'u la'oi .FIFO. jai sarcu najenai le du'u xrani
	sw	t1,	UARTLCR_H_OFFSET(uart_t0)

	/* DROP t1 */
main_init_uart_baud:
	// (125 * 10 ^ 6) / 31250 = 4000
	li	t1,	4000
	sw	t1,	UARTIBRD_OFFSET(uart_t0)

	/* DROP t1 */
main_init_uart_tolsti:
	li	t1,	(1 << UARTCR_UARTEN_BIT) | (1 << UARTCR_RXE_BIT)
	sw	t1,	UARTCR_OFFSET(uart_t0)

	/* DROP t1 */

	#undef	uart_t0

main_sync_facki:
	// TODO: .i xu sarcu
	//       .i xu lo me'oi .UART. minji cu zmiku lo su'u facki pe'a

// | ni'o la'o zoi. main_frob .zoi. jai rinka lo su'u tcidu ko'a goi lo me'oi .MIDI. datni je cu benji lo xe fanva be ko'a lo me'oi .USB. minji ce'o cu rapli pe'a zukte tu'a la'o zoi. main_lupe .zoi.
// .i ku'i la .varik. na birti lo du'u xu kau lo me'oi .DMA. co'e cu banzuka
main_frob:
	#define	dma_base_t0	t0
	li	dma_base_t0,	DMA_BASE
	
	li	t1,	UARTx_BASE(UART_MIDI) + UARTDR_OFFSET + (UARTDR_DATA_BIT >> 2)	// .i jinvi le du'u li re cu jai sarcu kei fo zo'e joi tu'a sa'u lo valsi pe'a namcu
	sw	t1,	DMA_CHx_READ_ADDR_OFFSET(0)(dma_base_t0)

	/* DROP t1 */

	li	t1,	USBCTRL_DPRAM_BASE
	sw	t1,	DMA_CHx_WRITE_ADDR_OFFSET(0)(dma_base_t0)

	/* DROP t1 */

	li	t1,	(1 << DMA_CHx_CTRL_TRIG_EN_BIT) |\
			(0 << DMA_CHx_CTRL_TRIG_DATA_SIZE_BIT) |\
			(0 << DMA_CHx_CTRL_TRIG_INCR_READ_BIT) |\
			(0 << DMA_CHx_CTRL_TRIG_INCR_WRITE_BIT) |\
			((DMA_DREQ_UARTx_RX(0)) << DMA_CHx_CTRL_TRIG_TREQ_SEL_BIT)
	sw	t1,	DMA_CHx_CTRL_TRIG_OFFSET(0)(dma_base_t0)

	#undef	dma_base_t0

	/* DROP t[01] */

main_frob_stupiderr:
	wfi
