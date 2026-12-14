#include "shortcut.S"

#define	BFEXTR(rd,rs,b,s)\
	slli	rd,	rs,	32 - (b + s);\
	srli	rd,	rd,	32 - s

#define	REG_ALIAS_XOR_BITS	0x1000
#define	REG_ALIAS_SET_BITS	0x2000
#define	REG_ALIAS_CLR_BITS	0x3000

.data

.text

.global main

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

main_sync_facki:

main_lupe:
main_lupe_tcidu:
main_lupe_cusku:
main_lupe_fanmo:
	j	main_lupe
