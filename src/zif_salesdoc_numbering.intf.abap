INTERFACE zif_salesdoc_numbering
  PUBLIC .



  METHODS get_next_number

    RETURNING
              VALUE(rv_next_number) TYPE vbeln_va
    RAISING   cx_number_ranges
   .

ENDINTERFACE.
