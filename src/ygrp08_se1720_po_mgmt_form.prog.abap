FORM handle_browse_file.
  DATA: lt_file_table TYPE filetable,
        lv_rc         TYPE i,
        ls_file       TYPE file_table.

  CLEAR: gv_file, gt_file_paths.

  CALL METHOD cl_gui_frontend_services=>file_open_dialog
    EXPORTING
      window_title            = 'Select PO Data File'
      multiselection          = abap_false
    CHANGING
      file_table              = lt_file_table
      rc                      = lv_rc
    EXCEPTIONS
      file_open_dialog_failed = 1
      cntl_error              = 2
      error_no_gui            = 3
      not_supported_by_gui    = 4
      OTHERS                  = 5.

  IF sy-subrc <> 0.
    MESSAGE e020(ygroup08_se1720).
    RETURN.
  ENDIF.

  IF lt_file_table IS INITIAL.
    MESSAGE e021(ygroup08_se1720).
    RETURN.
  ENDIF.

  READ TABLE lt_file_table INTO ls_file INDEX 1.
  IF sy-subrc = 0.
    gv_file = ls_file-filename.
    APPEND ls_file-filename TO gt_file_paths.
  ELSE.
    MESSAGE e022(ygroup08_se1720).
  ENDIF.

ENDFORM.

FORM handle_execute_upload.
  IF gv_okcode = 'SIMU'.
    gv_test_run = abap_true.
    MESSAGE i023(ygroup08_se1720).
  ELSE.
    gv_test_run = abap_false.
    MESSAGE i024(ygroup08_se1720).
  ENDIF.

  IF gv_file IS INITIAL.
    MESSAGE e025(ygroup08_se1720).
    RETURN.
  ENDIF.

  CLEAR gt_raw.
  CALL METHOD cl_gui_frontend_services=>gui_upload
    EXPORTING
      filename = gv_file
      filetype = 'ASC'
    CHANGING
      data_tab = gt_raw
    EXCEPTIONS
      OTHERS   = 1.
  IF sy-subrc <> 0.
    MESSAGE e026(ygroup08_se1720).
    RETURN.
  ENDIF.

  IF gt_raw IS INITIAL.
    MESSAGE w027(ygroup08_se1720).
    RETURN.
  ENDIF.

  CLEAR: gt_po_in, gt_result, gt_parse_err, gv_rows_ok, gv_rows_ng.

  PERFORM parse_raw_data.

  IF gt_parse_err IS NOT INITIAL.
    MESSAGE w028(ygroup08_se1720).
    PERFORM display_parse_errors .
    RETURN.
  ENDIF.

  IF gt_po_in IS INITIAL.
    MESSAGE w029(ygroup08_se1720).
    RETURN.
  ENDIF.

  PERFORM process_parsed_data
    USING    gt_po_in
    CHANGING gt_result.

  MESSAGE s030(ygroup08_se1720).
  PERFORM display_upload_results
    USING gt_result.

ENDFORM.

FORM parse_raw_data.
  DATA: ls_raw     TYPE ty_line,
        lt_words   TYPE ty_t_words,
        ls_po_in   TYPE gty_po_in_row,
        lv_row_idx TYPE i.

  DATA: lv_temp_menge TYPE string,
        lv_temp_netpr TYPE string,
        lo_error      TYPE REF TO cx_root,
        lv_error_text TYPE string.

  CLEAR: gt_po_in, gt_parse_err, gv_rows_ok, gv_rows_ng.
  lv_row_idx = 0.
  DATA(lv_delimiter) = cl_abap_char_utilities=>horizontal_tab.

  LOOP AT gt_raw INTO ls_raw.
    lv_row_idx = lv_row_idx + 1.
    IF lv_row_idx = 1. CONTINUE. ENDIF.
    IF ls_raw IS INITIAL. CONTINUE. ENDIF.

    SPLIT ls_raw AT lv_delimiter INTO TABLE lt_words.
    CLEAR: ls_po_in, lv_temp_menge, lv_temp_netpr.

    TRY.
        ls_po_in-file_id = gv_file.
        ls_po_in-row_no  = lv_row_idx.
        READ TABLE lt_words INDEX 1 INTO ls_po_in-action.
        READ TABLE lt_words INDEX 2 INTO ls_po_in-header-ebeln.
        READ TABLE lt_words INDEX 3 INTO ls_po_in-item-ebelp.
        READ TABLE lt_words INDEX 4 INTO ls_po_in-header-bsart.
        READ TABLE lt_words INDEX 5 INTO ls_po_in-header-bukrs.
        READ TABLE lt_words INDEX 6 INTO ls_po_in-header-ekorg.
        READ TABLE lt_words INDEX 7 INTO ls_po_in-header-ekgrp.
        READ TABLE lt_words INDEX 8 INTO ls_po_in-header-lifnr.
        READ TABLE lt_words INDEX 9 INTO ls_po_in-item-matnr.
        READ TABLE lt_words INDEX 11 INTO ls_po_in-item-meins.
        READ TABLE lt_words INDEX 13 INTO ls_po_in-item-werks.
        READ TABLE lt_words INDEX 14 INTO ls_po_in-item-lgort.
        READ TABLE lt_words INDEX 15 INTO ls_po_in-header-loekz.
        READ TABLE lt_words INDEX 16 INTO ls_po_in-item-loekz.

        READ TABLE lt_words INDEX 10 INTO lv_temp_menge.
        READ TABLE lt_words INDEX 12 INTO lv_temp_netpr.

        ls_po_in-item-menge = lv_temp_menge.
        ls_po_in-item-netpr = lv_temp_netpr.

      CATCH cx_sy_itab_line_not_found INTO lo_error.
        gv_rows_ng = gv_rows_ng + 1.
        APPEND VALUE #( row_ix = lv_row_idx
                        reason = |Not enough columns: { lo_error->get_text( ) }|
                        raw    = ls_raw ) TO gt_parse_err.
        CONTINUE.
      CATCH cx_sy_conversion_error INTO lo_error.
        gv_rows_ng = gv_rows_ng + 1.
        APPEND VALUE #( row_ix = lv_row_idx
                        reason = |Wrong number format: { lo_error->get_text( ) }|
                        raw    = ls_raw ) TO gt_parse_err.
        CONTINUE.
    ENDTRY.

    IF ls_po_in-action IS INITIAL OR
       ( ls_po_in-header-ebeln IS INITIAL AND ls_po_in-action = gc_act_update ) OR
       ( ls_po_in-header-ebeln IS INITIAL AND ls_po_in-action = gc_act_delete ).
      gv_rows_ng = gv_rows_ng + 1.
      APPEND VALUE #( row_ix = lv_row_idx
                      reason = TEXT-033
                      raw    = ls_raw ) TO gt_parse_err.
    ELSE.
      gv_rows_ok = gv_rows_ok + 1.
      APPEND ls_po_in TO gt_po_in.
    ENDIF.
  ENDLOOP.
ENDFORM.

FORM process_parsed_data
  USING
    it_po_in  TYPE ty_t_po_in
  CHANGING
    ct_result TYPE ty_t_result.

  DATA: lt_items  TYPE ty_t_po_item_in,
        ls_header TYPE gty_po_header_in,
        lv_ebeln  TYPE ebeln,
        lt_return TYPE bapiret2_t.
  DATA: lt_group_members TYPE ty_t_po_in.

  LOOP AT it_po_in ASSIGNING FIELD-SYMBOL(<fs_row>)
    GROUP BY ( action  = <fs_row>-action
               ebeln   = <fs_row>-header-ebeln
               file_id = <fs_row>-file_id )
    ASCENDING
    ASSIGNING FIELD-SYMBOL(<group_key>).

    CLEAR: lt_items, ls_header, lt_return, lv_ebeln, lt_group_members.
    LOOP AT GROUP <group_key> ASSIGNING FIELD-SYMBOL(<fs_member>).
      IF sy-tabix = 1.
        ls_header = <fs_member>-header.
      ENDIF.
      APPEND <fs_member>-item TO lt_items.
      APPEND <fs_member> TO lt_group_members.
    ENDLOOP.

    CASE <group_key>-action.
      WHEN gc_act_create. " 'C'
        PERFORM z_po_create
          USING    ls_header
                   lt_items
          CHANGING lv_ebeln
                   lt_return.
        PERFORM log_bapi_result
          USING    <group_key>-file_id
                   <group_key>-action
                   lv_ebeln
                   lt_return
                   lt_group_members
          CHANGING ct_result.
      WHEN gc_act_update. " 'U'
        PERFORM update_po_single
          USING    ls_header
                   lt_items
          CHANGING lt_return.
        PERFORM log_bapi_result
          USING    <group_key>-file_id
                   <group_key>-action
                   ls_header-ebeln
                   lt_return
                   lt_group_members
          CHANGING ct_result.
      WHEN gc_act_delete.
        ls_header-loekz = 'L'.
        LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<fs_item>).
          <fs_item>-loekz = 'L'.
        ENDLOOP.
        PERFORM update_po_single
          USING    ls_header
                   lt_items
          CHANGING lt_return.
        PERFORM log_bapi_result
          USING    <group_key>-file_id
                   <group_key>-action
                   ls_header-ebeln
                   lt_return
                   lt_group_members
          CHANGING ct_result.
    ENDCASE.
  ENDLOOP.
ENDFORM.

FORM log_bapi_result
  USING
    iv_file_id       TYPE ty_file_id
    iv_action        TYPE c
    iv_ebeln         TYPE ebeln
    it_return        TYPE bapiret2_t
    it_group_members TYPE ty_t_po_in
  CHANGING
    ct_result        TYPE ty_t_result.

  DATA: ls_return TYPE bapiret2.
  READ TABLE it_return WITH KEY type = 'E' TRANSPORTING NO FIELDS.
  DATA(lv_subrc_e) = sy-subrc.
  READ TABLE it_return WITH KEY type = 'A' TRANSPORTING NO FIELDS.
  DATA(lv_subrc_a) = sy-subrc.

  IF lv_subrc_e = 0 OR lv_subrc_a = 0.
    LOOP AT it_return INTO ls_return WHERE type = 'E' OR type = 'A'.
      APPEND VALUE #( file_id = iv_file_id
                      ebeln   = iv_ebeln
                      row_no  = ls_return-row
                      ebelp   = ls_return-parameter(3)
                      action  = iv_action
                      status  = gc_status_err
                      message = ls_return-message
                    ) TO ct_result.
    ENDLOOP.
  ELSE.
    LOOP AT it_group_members INTO DATA(ls_member).
      APPEND VALUE #( file_id = ls_member-file_id
                      row_no  = ls_member-row_no
                      ebeln   = iv_ebeln
                      ebelp   = ls_member-item-ebelp
                      action  = iv_action
                      status  = gc_status_ok
                      message = |{ TEXT-034 }|
                    ) TO ct_result.
    ENDLOOP.
  ENDIF.
ENDFORM.

FORM display_upload_results
  USING
    it_result TYPE ty_t_result.

  IF it_result IS INITIAL.
    MESSAGE 'No results to display.' TYPE 'I'.
    RETURN.
  ENDIF.

  " Dùng SALV để hiển thị ALV đơn giản
  TRY.
      cl_salv_table=>factory(
        IMPORTING
          r_salv_table = DATA(lo_salv)
        CHANGING
          t_table      = it_result ).
    CATCH cx_salv_msg.
      MESSAGE 'Error creating result ALV.' TYPE 'E'.
      RETURN.
  ENDTRY.

  " Kích hoạt các chức năng ALV chuẩn (sort, filter,...)
  lo_salv->get_functions( )->set_all( abap_true ).

  " Thêm Title cho Pop-up
  DATA(lo_display) = lo_salv->get_display_settings( ).
  lo_display->set_list_header( 'Upload Process Results' ). " Title bạn muốn

  " *** BẮT ĐẦU SỬA LỖI TIÊU ĐỀ CỘT ***
  DATA(lo_cols) = lo_salv->get_columns( ).
  TRY.
      " Đặt tiêu đề cho các cột không có tiêu đề DDIC
      lo_cols->get_column( 'FILE_ID' )->set_long_text( 'File Path' ).
      lo_cols->get_column( 'FILE_ID' )->set_medium_text( 'File Path' ).
      lo_cols->get_column( 'FILE_ID' )->set_short_text( 'File' ).

      lo_cols->get_column( 'ROW_NO' )->set_long_text( 'File Row' ).
      lo_cols->get_column( 'ROW_NO' )->set_medium_text( 'Row' ).
      lo_cols->get_column( 'ROW_NO' )->set_short_text( 'Row' ).

      lo_cols->get_column( 'ACTION' )->set_long_text( 'Action' ).
      lo_cols->get_column( 'ACTION' )->set_medium_text( 'Act.' ).
      lo_cols->get_column( 'ACTION' )->set_short_text( 'Act.' ).

      lo_cols->get_column( 'STATUS' )->set_long_text( 'Status' ).
      lo_cols->get_column( 'STATUS' )->set_medium_text( 'Stat.' ).
      lo_cols->get_column( 'STATUS' )->set_short_text( 'Stat.' ).

      lo_cols->get_column( 'MESSAGE' )->set_long_text( 'Message' ).
      lo_cols->get_column( 'MESSAGE' )->set_medium_text( 'Message' ).
      lo_cols->get_column( 'MESSAGE' )->set_short_text( 'Message' ).

    CATCH cx_salv_not_found.
      " Bỏ qua nếu tên cột bị sai
  ENDTRY.

  " Hiển thị ALV trong Pop-up
  lo_salv->set_screen_popup(
    start_column = 10
    end_column   = 120
    start_line   = 5
    end_line     = 20 ).

  lo_salv->display( ).

ENDFORM.

FORM display_parse_errors.

  IF gt_parse_err IS INITIAL.
    MESSAGE i031(ygroup08_se1720).
    RETURN.
  ENDIF.

  TRY.
      cl_salv_table=>factory(
        IMPORTING
          r_salv_table = DATA(lo_salv)
        CHANGING
          t_table      = gt_parse_err ).
    CATCH cx_salv_msg.
      MESSAGE e032(ygroup08_se1720).
      RETURN.
  ENDTRY.

  lo_salv->get_functions( )->set_all( abap_true ).
  DATA(lo_display) = lo_salv->get_display_settings( ).
  lo_display->set_list_header( TEXT-010 ).
  DATA(lo_cols) = lo_salv->get_columns( ).
  TRY.
      lo_cols->get_column( 'ROW_IX' )->set_long_text( 'File Row' ).
      lo_cols->get_column( 'REASON' )->set_long_text( 'Error Reason' ).
      lo_cols->get_column( 'TOKEN' )->set_long_text( 'Token' ).
      lo_cols->get_column( 'RAW' )->set_long_text( 'Raw Data' ).
    CATCH cx_salv_not_found.
  ENDTRY.

  lo_salv->set_screen_popup(
    start_column = 10
    end_column   = 120
    start_line   = 5
    end_line     = 20 ).

  lo_salv->display( ).

ENDFORM.
