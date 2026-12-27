_Head:
  adr   x1, _Payload    /* Set _Entry address */
  b     _Start          /* Jump to the real code */

#if REQUIRES_KERNEL_HEADER == 1
_StackBase:
  .quad FD_BASE         /* Text Offset */

_StackSize:
  .quad FD_SIZE         /* Image Size */
  .quad 0               /* Flags */
  .quad 0               /* Reserved */
  .quad 0               /* Reserved */
  .quad 0               /* Reserved */
  .ascii "ARM\x64"      /* ARM64 Magic */
  .long 0               /* Reserved */
#endif

_Start:
  mov   x4, x1
  ldr   x5, =FD_BASE
  cmp   x4, x5
  beq   _Entry
  ldr   x6, =FD_SIZE

_CopyLoop:
  ldp   x2, x3, [x4], #16
  stp   x2, x3, [x5], #16
  subs  x6, x6, #16
  b.ne  _CopyLoop

  /* If an XNUP payload follows SILICIUM_UEFI.fd, copy it to 0xA1000000 */
  ldr   w2, [x4]
  ldr   w3, =0x50554E58
  cmp   w2, w3
  b.ne  _JumpUefi
  ldr   w6, [x4, #4]
  add   x6, x6, #23
  and   x6, x6, #~15
  ldr   x5, =0xA1000000

_CopyPayload:
  ldp   x2, x3, [x4], #16
  stp   x2, x3, [x5], #16
  subs  x6, x6, #16
  b.gt  _CopyPayload

_JumpUefi:
  ldr   x5, =FD_BASE

_Entry:
  br    x5

_Dead:
  b     _Dead

.ltorg
.align 4

_Payload: