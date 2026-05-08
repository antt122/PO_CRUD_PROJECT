*  &---------------------------------------------------------------------*
*  & Include YGRP08_SE1720_PO_MGMT_PRINT
*  &---------------------------------------------------------------------*



FORM PRINT_PO.
  DATA: LV_FM_NAME        TYPE RS38L_FNAM,      "Biến chứa tên Function Module
        LS_CONTROL_PARAM  TYPE SSFCTRLOP,   "Cài đặt control (preview)
        LS_OUTPUT_OPTIONS TYPE SSFCOMPOP.  "Cài đặt output

  IF GV_PO IS INITIAL.
    MESSAGE E001(YGROUP08_SE1720).
    RETURN.
  ENDIF.

  CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
    EXPORTING
      FORMNAME           = 'ZSF_GROUP08_PO_PRINT'
    IMPORTING
      FM_NAME            = LV_FM_NAME
    EXCEPTIONS
      NO_FORM            = 1
      NO_FUNCTION_MODULE = 2
      OTHERS             = 3.

  IF SY-SUBRC <> 0.
    MESSAGE E002(YGROUP08_SE1720).
    RETURN.
  ENDIF.

  LS_CONTROL_PARAM-NO_DIALOG = ' '.
  LS_CONTROL_PARAM-PREVIEW   = 'X'.

  CALL FUNCTION LV_FM_NAME
    EXPORTING
      CONTROL_PARAMETERS = LS_CONTROL_PARAM
      OUTPUT_OPTIONS     = LS_OUTPUT_OPTIONS
      USER_SETTINGS      = ' '
      PO_NUMBER          = GV_PO
    EXCEPTIONS
      FORMATTING_ERROR   = 1
      INTERNAL_ERROR     = 2
      SEND_ERROR         = 3
      USER_CANCELED      = 4
      OTHERS             = 5.

  IF SY-SUBRC = 0.
    MESSAGE S003(YGROUP08_SE1720).
  ELSEIF SY-SUBRC = 4.
    MESSAGE I004(YGROUP08_SE1720).
  ELSE.
    MESSAGE E005(YGROUP08_SE1720).
  ENDIF.

ENDFORM.
