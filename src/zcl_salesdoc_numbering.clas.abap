CLASS zcl_salesdoc_numbering DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES zif_salesdoc_numbering .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SALESDOC_NUMBERING IMPLEMENTATION.


  METHOD zif_salesdoc_numbering~get_next_number.
    TRY.

        cl_numberrange_runtime=>number_get( EXPORTING nr_range_nr = '01'
                                                      object = 'ZVBELNRAP'
                                            IMPORTING number = DATA(lv_vbeln) ).
      CATCH cx_number_ranges INTO DATA(lx_msgs).

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
