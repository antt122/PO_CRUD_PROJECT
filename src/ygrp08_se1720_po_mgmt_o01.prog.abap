*---------------------------------------------------------------------*
*  INCLUDE YGRP08_SE1720_PO_MGMT_O01
*---------------------------------------------------------------------*

MODULE STATUS_1100 OUTPUT.
  SET PF-STATUS 'S1100'.
  SET TITLEBAR 'T1100'.
ENDMODULE.

MODULE STATUS_0100 OUTPUT.
  SET PF-STATUS 'S100'.
  SET TITLEBAR 'T0100'.
  P_EBELN = GV_PO.
ENDMODULE.

MODULE STATUS_0200 OUTPUT.
  SET PF-STATUS 'S200'.
  SET TITLEBAR 'T0200'.
ENDMODULE.

MODULE STATUS_0500 OUTPUT.
  SET PF-STATUS 'S500'.
  SET TITLEBAR 'T500'.
  LOOP AT SCREEN.

    CASE SCREEN-NAME.
      WHEN 'GV_PO' OR 'S_BUKRS' OR 'S_BSART' OR 'S_LIFNR' OR 'S_EKORG' OR 'S_EKGRP'.
        SCREEN-INPUT = 0.
        MODIFY SCREEN.
    ENDCASE.
  ENDLOOP.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Module STATUS_300 OUTPUT
*&---------------------------------------------------------------------*

MODULE STATUS_300 OUTPUT.
  SET PF-STATUS 'S300'.
  SET TITLEBAR  'T300'.
ENDMODULE.

*&---------------------------------------------------------------------*
*& Module  load_po_header_data  OUTPUT
*&---------------------------------------------------------------------*

MODULE LOAD_PO_HEADER_DATA OUTPUT.
  DATA: LS_EKKO TYPE EKKO.

  IF GV_PO IS NOT INITIAL AND ( GV_PO <> GV_LOADED_PO OR S_BUKRS IS INITIAL ).

    SELECT SINGLE *
      FROM EKKO
      INTO LS_EKKO
      WHERE EBELN = GV_PO.


    IF SY-SUBRC <> 0.
      MESSAGE E012(YGROUP08_SE1720).
      LEAVE TO SCREEN 1000.
    ENDIF.

    S_BUKRS = LS_EKKO-BUKRS.
    S_BSART = LS_EKKO-BSART.
    S_LIFNR = LS_EKKO-LIFNR.
    S_EKORG = LS_EKKO-EKORG.
    S_EKGRP = LS_EKKO-EKGRP.

    GV_LOADED_PO = GV_PO.

    CLEAR: S_EBELP, S_MATNR, S_MENGE, S_NETPR, S_WERKS, S_LGORT,
           GV_LOADED_ITEM.
  ENDIF.
ENDMODULE.
