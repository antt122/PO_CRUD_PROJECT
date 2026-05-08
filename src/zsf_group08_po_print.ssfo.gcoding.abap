CHECK PO_NUMBER IS NOT INITIAL.

* Doc thong tin header
SELECT SINGLE *
  FROM EKKO
  INTO GS_EKKO
  WHERE ebeln = PO_NUMBER.

* Doc thong tin item
IF sy-subrc = 0.
  SELECT *
    FROM EKPO
    INTO TABLE GT_EKPO
    WHERE ebeln = PO_NUMBER.
ENDIF.
