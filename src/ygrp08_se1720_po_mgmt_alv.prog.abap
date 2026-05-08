*---------------------------------------------------------------------*
*  INCLUDE YGRP08_SE1720_PO_MGMT_ALV
*---------------------------------------------------------------------*
FORM FETCH_AND_DISPLAY_ALV_400.
  " Get data
  PERFORM DATA_FETCH.

  IF GT_ALV_MAIN IS INITIAL.
    PERFORM CLEAR_GRIDS.
    MESSAGE |Purchase Order { GV_PO } not found.| TYPE 'I'.
  ELSE.
    PERFORM ALV_GRID_DISPLAY USING 'GO_GRID_MAIN'. " Display Header
    PERFORM ALV_GRID_DISPLAY USING 'GO_GRID_ITEM'. " Display Item
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form FREE_ALV_OBJECTS
*&---------------------------------------------------------------------*
FORM FREE_ALV_OBJECTS.

  IF GO_GRID_MAIN IS BOUND.
    GO_GRID_MAIN->FREE( ).
    CLEAR GO_GRID_MAIN.
  ENDIF.
  IF GO_GRID_ITEM IS BOUND.
    GO_GRID_ITEM->FREE( ).
    CLEAR GO_GRID_ITEM.
  ENDIF.

  IF GO_CONT_MAIN IS BOUND.
    GO_CONT_MAIN->FREE( ).
    CLEAR GO_CONT_MAIN.
  ENDIF.
  IF GO_CONT_ITEM IS BOUND.
    GO_CONT_ITEM->FREE( ).
    CLEAR GO_CONT_ITEM.
  ENDIF.

  CALL METHOD CL_GUI_CFW=>FLUSH.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form DATA_FETCH
*&---------------------------------------------------------------------*
FORM DATA_FETCH.
  CLEAR: GT_ALV_MAIN[], GT_ALV_ITEM[].

  SELECT *
    FROM EKKO
    INTO TABLE @GT_ALV_MAIN
    WHERE EBELN = @GV_PO.

  IF SY-SUBRC = 0.
    SELECT *
      FROM EKPO
      INTO TABLE @GT_ALV_ITEM
      WHERE EBELN = @GV_PO.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form CLEAR_GRIDS
*&---------------------------------------------------------------------*
FORM CLEAR_GRIDS.
  CLEAR: GT_ALV_MAIN, GT_ALV_ITEM.

  IF GO_GRID_MAIN IS BOUND.
    GO_GRID_MAIN->REFRESH_TABLE_DISPLAY( ).
  ENDIF.

  IF GO_GRID_ITEM IS BOUND.
    GO_GRID_ITEM->REFRESH_TABLE_DISPLAY( ).
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form ALV_GRID_DISPLAY
*&---------------------------------------------------------------------*
FORM ALV_GRID_DISPLAY USING PV_GRID_NM TYPE FIELDNAME.
  PERFORM: ALV_LAYOUT USING PV_GRID_NM,
           ALV_VARIANT USING PV_GRID_NM,
           ALV_TOOLBAR USING PV_GRID_NM,
           ALV_FIELDCATALOG USING PV_GRID_NM,
           ALV_OUTTAB_DISPLAY USING PV_GRID_NM.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form ALV_LAYOUT
*&---------------------------------------------------------------------*
FORM ALV_LAYOUT USING PV_GRID_NM TYPE FIELDNAME.
  CLEAR: GV_GRID_TITLE, GS_LAYOUT.

  CASE PV_GRID_NM.
    WHEN 'GO_GRID_MAIN'.
      GS_LAYOUT-NO_ROWMARK = ABAP_TRUE.
    WHEN 'GO_GRID_ITEM'.
      GS_LAYOUT-NO_ROWMARK = ABAP_TRUE.
  ENDCASE.

  PERFORM ALV_SET_GRIDTITLE USING PV_GRID_NM.

  GS_LAYOUT = VALUE #(
      NO_ROWINS  = ABAP_ON
      SEL_MODE   = 'D'
      STYLEFNAME = 'STYLE'
      SMALLTITLE = ABAP_ON
      CWIDTH_OPT = ABAP_ON
      GRID_TITLE = GV_GRID_TITLE
  ).
ENDFORM.

*&---------------------------------------------------------------------*
*& Form ALV_SET_GRIDTITLE
*&---------------------------------------------------------------------*
FORM ALV_SET_GRIDTITLE USING PV_GRID_NM TYPE FIELDNAME.
  DATA: LV_ENTRY TYPE I,
        LV_TITLE TYPE ITEX132.
  CLEAR: LV_ENTRY, LV_TITLE.

  CASE PV_GRID_NM.
    WHEN 'GO_GRID_MAIN'.
      LV_TITLE = 'PO Header Data'.
      LV_ENTRY = LINES( GT_ALV_MAIN ).
    WHEN 'GO_GRID_ITEM'.
      LV_TITLE = 'PO Item Data'.
      LV_ENTRY = LINES( GT_ALV_ITEM ).
  ENDCASE.

  PERFORM SET_ALV-TITLE_WITH_TOTAL USING LV_TITLE LV_ENTRY
                                CHANGING GV_GRID_TITLE.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form SET_ALV-TITLE_WITH_TOTAL
*&---------------------------------------------------------------------*
FORM SET_ALV-TITLE_WITH_TOTAL USING PV_TITLE TYPE ITEX132
                                    PV_ENTRY TYPE I
                          CHANGING PV_ALVT1 TYPE LVC_TITLE.
  CONSTANTS: LC_TOTAL_TEXT  TYPE STRING VALUE '(TOTAL : ',
             LC_RIGHT_PAREN TYPE STRING VALUE ')'.
  CLEAR: PV_ALVT1.
  WRITE PV_ENTRY TO PV_ALVT1.
  CONDENSE PV_ALVT1.

  PV_ALVT1 = |{ PV_TITLE } { LC_TOTAL_TEXT } { PV_ALVT1 } { LC_RIGHT_PAREN } |.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form ALV_VARIANT
*&---------------------------------------------------------------------*
FORM ALV_VARIANT USING PV_GRID_NM TYPE FIELDNAME.
  CLEAR GS_VARIANT.
  GS_VARIANT-REPORT = SY-REPID.
  GS_VARIANT-USERNAME = SY-UNAME.

  CASE PV_GRID_NM.
    WHEN 'GO_GRID_MAIN'.
      GS_VARIANT-HANDLE = 'MAIN'.
    WHEN 'GO_GRID_ITEM'.
      GS_VARIANT-HANDLE = 'ITEM'.
  ENDCASE.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form ALV_TOOLBAR
*&---------------------------------------------------------------------*
FORM ALV_TOOLBAR USING PV_GRID_NM TYPE FIELDNAME.
  CLEAR GT_EXCLUDE.

  CASE PV_GRID_NM.
    WHEN 'GO_GRID_MAIN'.
      PERFORM GET_ALV_EXCLUDE_TB_FUNC USING GT_EXCLUDE.
    WHEN 'GO_GRID_ITEM'.
      PERFORM GET_ALV_EXCLUDE_TB_FUNC USING GT_EXCLUDE.
    WHEN OTHERS.
  ENDCASE.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form GET_ALV_EXCLUDE_TB_FUNC
*&---------------------------------------------------------------------*
FORM GET_ALV_EXCLUDE_TB_FUNC USING PT_EXCLUDE TYPE UI_FUNCTIONS.
  PT_EXCLUDE = VALUE #(
        ( CL_GUI_ALV_GRID=>MC_FC_CHECK )
        ( CL_GUI_ALV_GRID=>MC_FC_REFRESH )
        ( CL_GUI_ALV_GRID=>MC_FC_LOC_CUT )
        ( CL_GUI_ALV_GRID=>MC_FC_LOC_COPY )
        ( CL_GUI_ALV_GRID=>MC_FC_LOC_PASTE_NEW_ROW )
        ( CL_GUI_ALV_GRID=>MC_FC_LOC_UNDO )
        ( CL_GUI_ALV_GRID=>MC_FC_LOC_PASTE )
        ( CL_GUI_ALV_GRID=>MC_FC_LOC_APPEND_ROW )
        ( CL_GUI_ALV_GRID=>MC_FC_LOC_INSERT_ROW )
        ( CL_GUI_ALV_GRID=>MC_FC_LOC_DELETE_ROW )
        ( CL_GUI_ALV_GRID=>MC_FC_LOC_COPY_ROW )
        ( CL_GUI_ALV_GRID=>MC_FC_PRINT )
        ( CL_GUI_ALV_GRID=>MC_FC_PRINT_PREV )
        ( CL_GUI_ALV_GRID=>MC_FC_GRAPH )
        ( CL_GUI_ALV_GRID=>MC_FC_INFO )
  ).
ENDFORM.

*&---------------------------------------------------------------------*
*& Form ALV_FIELDCATALOG
*&---------------------------------------------------------------------*
FORM ALV_FIELDCATALOG USING PV_GRID_NM TYPE FIELDNAME.
  CASE PV_GRID_NM.
    WHEN 'GO_GRID_MAIN'.
      IF GT_FCAT_MAIN IS INITIAL.
        PERFORM ALV_FIELDCATALOG_MAIN CHANGING GT_FCAT_MAIN.
      ENDIF.
    WHEN 'GO_GRID_ITEM'.
      IF GT_FCAT_ITEM IS INITIAL.
        PERFORM ALV_FIELDCATALOG_ITEM CHANGING GT_FCAT_ITEM.
      ENDIF.
    WHEN OTHERS.
  ENDCASE.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form ALV_FIELDCATALOG_MAIN
*&---------------------------------------------------------------------*
FORM ALV_FIELDCATALOG_MAIN CHANGING PT_FCAT TYPE LVC_T_FCAT.
  DATA LT_FCAT_SLIS TYPE SLIS_T_FIELDCAT_ALV.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      I_STRUCTURE_NAME       = 'EKKO'
    CHANGING
      CT_FIELDCAT            = LT_FCAT_SLIS
    EXCEPTIONS
      INCONSISTENT_INTERFACE = 1
      PROGRAM_ERROR          = 2
      OTHERS                 = 3.
  IF SY-SUBRC = 0.
    PT_FCAT = CORRESPONDING #( LT_FCAT_SLIS ).
  ENDIF.

  DEFINE _MAPPING_FIELDCAT.
    WHEN &1.
      <LFS_FIELDCAT>-COL_OPT   = ABAP_ON.
      <LFS_FIELDCAT>-COLTEXT   = &2.
      <LFS_FIELDCAT>-SELTEXT   = &2.
  END-OF-DEFINITION.

  LOOP AT PT_FCAT ASSIGNING FIELD-SYMBOL(<LFS_FIELDCAT>).

    <LFS_FIELDCAT>-TECH    = ABAP_ON.
    <LFS_FIELDCAT>-NO_OUT   = ABAP_ON.

    CASE <LFS_FIELDCAT>-FIELDNAME.
        _MAPPING_FIELDCAT: 'EBELN' 'PO Number'.
        _MAPPING_FIELDCAT: 'BUKRS' 'Company Code'.
        _MAPPING_FIELDCAT: 'BSART' 'Document Type'.
        _MAPPING_FIELDCAT: 'LIFNR' 'Vendor'.
        _MAPPING_FIELDCAT: 'EKORG' 'Purch. Org.'.
        _MAPPING_FIELDCAT: 'EKGRP' 'Purch. Group'.
        _MAPPING_FIELDCAT: 'LOEKZ' 'Del. Indicator'.
    ENDCASE.

    IF <LFS_FIELDCAT>-COLTEXT IS NOT INITIAL.
      <LFS_FIELDCAT>-TECH    = ABAP_OFF.
      <LFS_FIELDCAT>-NO_OUT   = ABAP_OFF.
    ENDIF.
  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form ALV_FIELDCATALOG_ITEM
*&---------------------------------------------------------------------*
FORM ALV_FIELDCATALOG_ITEM CHANGING PT_FCAT TYPE LVC_T_FCAT.
  DATA LT_FCAT_SLIS TYPE SLIS_T_FIELDCAT_ALV.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      I_STRUCTURE_NAME       = 'EKPO'
    CHANGING
      CT_FIELDCAT            = LT_FCAT_SLIS
    EXCEPTIONS
      INCONSISTENT_INTERFACE = 1
      PROGRAM_ERROR          = 2
      OTHERS                 = 3.
  IF SY-SUBRC = 0.
    PT_FCAT = CORRESPONDING #( LT_FCAT_SLIS ).
  ENDIF.

  DEFINE _MAPPING_FIELDCAT.
    WHEN &1.
      <LFS_FIELDCAT>-COL_OPT   = ABAP_ON.
      <LFS_FIELDCAT>-COLTEXT   = &2.
      <LFS_FIELDCAT>-SELTEXT   = &2.
  END-OF-DEFINITION.

  LOOP AT PT_FCAT ASSIGNING FIELD-SYMBOL(<LFS_FIELDCAT>).

    <LFS_FIELDCAT>-TECH    = ABAP_ON.
    <LFS_FIELDCAT>-NO_OUT   = ABAP_ON.

    CASE <LFS_FIELDCAT>-FIELDNAME.
        _MAPPING_FIELDCAT: 'EBELP' 'PO Item'.
        _MAPPING_FIELDCAT: 'MATNR' 'Material'.
        _MAPPING_FIELDCAT: 'MENGE' 'PO Quantity'.
        _MAPPING_FIELDCAT: 'MEINS' 'UoM'.
        _MAPPING_FIELDCAT: 'NETPR' 'Net Price'.
        _MAPPING_FIELDCAT: 'WERKS' 'Plant'.
        _MAPPING_FIELDCAT: 'LGORT' 'Stor. Location'.
        _MAPPING_FIELDCAT: 'LOEKZ' 'Del. Indicator'.
    ENDCASE.

    IF <LFS_FIELDCAT>-COLTEXT IS NOT INITIAL.
      <LFS_FIELDCAT>-TECH    =  ABAP_OFF.
      <LFS_FIELDCAT>-NO_OUT   = ABAP_OFF.
    ENDIF.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form ALV_OUTTAB_DISPLAY
*&---------------------------------------------------------------------*
FORM ALV_OUTTAB_DISPLAY USING PV_GRID_NM TYPE FIELDNAME.

  CASE PV_GRID_NM.
    WHEN 'GO_GRID_MAIN'.
      CHECK GO_GRID_MAIN IS BOUND.
      GO_GRID_MAIN->SET_READY_FOR_INPUT( I_READY_FOR_INPUT = 0 ). " 0 = Display only

      GO_GRID_MAIN->SET_TABLE_FOR_FIRST_DISPLAY(
        EXPORTING
          IS_VARIANT      = GS_VARIANT
          I_SAVE          = 'A'
          IS_LAYOUT       = GS_LAYOUT
          IT_TOOLBAR_EXCLUDING = GT_EXCLUDE
        CHANGING
          IT_OUTTAB       = GT_ALV_MAIN
          IT_FIELDCATALOG = GT_FCAT_MAIN
      ).
      CL_GUI_CONTROL=>SET_FOCUS( CONTROL = GO_GRID_MAIN ).

    WHEN 'GO_GRID_ITEM'.
      CHECK GO_GRID_ITEM IS BOUND.
      GO_GRID_ITEM->SET_READY_FOR_INPUT( I_READY_FOR_INPUT = 0 ).

      GO_GRID_ITEM->SET_TABLE_FOR_FIRST_DISPLAY(
        EXPORTING
          IS_VARIANT      = GS_VARIANT
          I_SAVE          = 'A'
          IS_LAYOUT       = GS_LAYOUT
          IT_TOOLBAR_EXCLUDING = GT_EXCLUDE
        CHANGING
          IT_OUTTAB       = GT_ALV_ITEM
          IT_FIELDCATALOG = GT_FCAT_ITEM
      ).
  ENDCASE.

  CL_GUI_CFW=>FLUSH( ).
ENDFORM.
*&---------------------------------------------------------------------*
*& Form create_alv_objects_400
*&---------------------------------------------------------------------*
FORM CREATE_ALV_OBJECTS_400.
  " Create container Header
  GO_CONT_MAIN = NEW #(
    REPID          = SY-REPID
    DYNNR          = SY-DYNNR
    CONTAINER_NAME = 'CC_MAIN'
  ).
  GO_GRID_MAIN = NEW #( I_PARENT = GO_CONT_MAIN ).

  " Create container Item
  GO_CONT_ITEM = NEW #(
    REPID          = SY-REPID
    DYNNR          = SY-DYNNR
    CONTAINER_NAME = 'CC_ITEM'
  ).
  GO_GRID_ITEM = NEW #( I_PARENT = GO_CONT_ITEM ).
ENDFORM.
