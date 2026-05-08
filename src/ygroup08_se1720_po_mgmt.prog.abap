*&---------------------------------------------------------------------*
*& Report YGROUP08_SE1720_PO_MGMT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
PROGRAM YGROUP08_SE1720_PO_MGMT.

*-- Include structure
INCLUDE YGRP08_SE1720_PO_MGMT_TOP.   " 1. Khai báo dữ liệu toàn cục
INCLUDE YGRP08_SE1720_PO_MGMT_BAPI.  " 2. Logic BAPI (Create/Update/Delete)
INCLUDE YGRP08_SE1720_PO_MGMT_FORM.  " 3. Logic Upload hàng loạt
INCLUDE YGRP08_SE1720_PO_MGMT_PRINT. " 4. Logic In Smartform
INCLUDE YGRP08_SE1720_PO_MGMT_O01.   " 5. TOÀN BỘ logic PBO (đã bao gồm _OI1)
INCLUDE YGRP08_SE1720_PO_MGMT_I01.   " 6. TOÀN BỘ logic PAI
INCLUDE YGRP08_SE1720_PO_MGMT_ALV.   " 7. ALV
