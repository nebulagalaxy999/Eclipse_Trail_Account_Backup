*CLASS lsc_zso_i_hdr DEFINITION INHERITING FROM cl_abap_behavior_saver.
*
*  PROTECTED SECTION.
*
*    METHODS save_modified REDEFINITION.
*
*ENDCLASS.

*CLASS lsc_zso_i_hdr IMPLEMENTATION.
*
*  METHOD save_modified.
*  ENDMETHOD.
*
*ENDCLASS.

CLASS lhc_Header DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Header RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Header RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Header RESULT result.

    METHODS approveOrder FOR MODIFY
      IMPORTING keys FOR ACTION Header~approveOrder RESULT result.

    METHODS setInitialHeaderData FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Header~setInitialHeaderData.

    METHODS setSalesOrderNumber FOR DETERMINE ON SAVE
      IMPORTING keys FOR Header~setSalesOrderNumber.

*    METHODS validateCustomer FOR VALIDATE ON SAVE
*      IMPORTING keys FOR Header~validateCustomer.


    METHODS check_mandatory FOR VALIDATE ON SAVE
      IMPORTING keys FOR Header~check_mandatory.
*    METHODS set_vbeln FOR DETERMINE ON SAVE
*      IMPORTING keys FOR Header~set_vbeln.

ENDCLASS.

CLASS lhc_Header IMPLEMENTATION.

  METHOD get_instance_features.

  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD approveOrder.

  "---------------------------------------
    " 1. Read current status
    "---------------------------------------
    READ ENTITIES OF ZSO_I_HDR IN LOCAL MODE
      ENTITY Header
      FIELDS ( OrderStatus )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_header)
      FAILED DATA(lt_failed).


          "---------------------------------------
    " 2. Prepare update table
    "---------------------------------------
    DATA lt_update TYPE TABLE FOR UPDATE ZSO_I_HDR.

    LOOP AT lt_header INTO DATA(ls_header).

      " Skip already approved records
      IF ls_header-OrderStatus = 'APPROVED'.

        APPEND VALUE #(
          %key = ls_header-%key
          %msg = new_message(
                    id       = 'ZSO_MSG'
                    number   = '001'
                    severity = if_abap_behv_message=>severity-error
                    v1       = 'Already Approved'
                  )
        ) TO reported-header.

        CONTINUE.
      ENDIF.

      " Prepare update
      APPEND VALUE #(
        %key        = ls_header-%key
        OrderStatus = 'APPROVED'
      ) TO lt_update.

    ENDLOOP.

     "---------------------------------------
    " 3. Update via RAP
    "---------------------------------------
    IF lt_update IS NOT INITIAL.

      MODIFY ENTITIES OF ZSO_I_HDR IN LOCAL MODE
        ENTITY Header
        UPDATE FIELDS ( OrderStatus )
        WITH lt_update
        REPORTED DATA(lt_upd_reported)
        failed datA(lt_upd_failed).

      " Merge messages
      reported-header = CORRESPONDING #(
        BASE ( reported-header )
        lt_upd_reported-header
      ).

    ENDIF.

    "---------------------------------------
    " 4. Return result ($self)
    "---------------------------------------
    result = VALUE #(
      FOR ls_key IN keys
        ( %key = ls_key-%key )
    ).


  ENDMETHOD.

  METHOD setInitialHeaderData.
  ENDMETHOD.

  METHOD setSalesOrderNumber.
  ENDMETHOD.

  METHOD check_mandatory .
    DATA : lt_current_bp TYPE SORTED TABLE OF /dmo/customer-customer_id
                     WITH UNIQUE KEY table_line.

    CLEAR lt_current_bp[].

    " 1) Read only what we need from the RAP buffer (latest user input)
    READ ENTITIES OF zso_i_hdr IN LOCAL MODE
    ENTITY Header
    FIELDS ( Kunnr ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_current_hdr).

    IF  lt_current_hdr IS INITIAL.
      RETURN.
    ENDIF.

    IF lt_current_hdr IS NOT INITIAL.


      lt_current_bp[] = VALUE #( FOR ls_current_hdr IN lt_current_hdr  WHERE ( kunnr IS NOT INITIAL ) ( ls_current_hdr-Kunnr ) ).

      IF  lt_current_bp IS NOT INITIAL.
        SELECT DISTINCT customer_id
          FROM /dmo/customer
          FOR ALL ENTRIES IN @lt_current_bp
          WHERE customer_id = @lt_current_bp-table_line
           ORDER BY PRIMARY KEY
           INTO TABLE @DATA(lt_bp_master).
      ENDIF.

*
      LOOP AT lt_current_hdr INTO DATA(ls_current_hdr_1).
        IF ls_current_hdr_1-kunnr IS INITIAL.
          APPEND VALUE #( %tky = ls_current_hdr_1-%tky )
             TO failed-header.

          APPEND VALUE #( %tky = ls_current_hdr_1-%tky
                          %element-kunnr = if_abap_behv=>mk-on
                          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                        text = 'Customer is blank' )
                         ) TO reported-header.

        ELSE.
          DATA(ls_bp_master) = VALUE #( lt_bp_master[ customer_id = ls_current_hdr_1-kunnr ] OPTIONAL ).
          IF  ls_bp_master-customer_id IS  INITIAL.
            APPEND VALUE #( %tky = ls_current_hdr_1-%tky )
            TO failed-header.

            APPEND VALUE #( %tky = ls_current_hdr_1-%tky
                            %element-kunnr = if_abap_behv=>mk-on
                            %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                          text = 'Invalid Customer' )
                           ) TO reported-header.
*
          ENDIF.
        ENDIF.

        IF ls_current_hdr_1-Waerk IS INITIAL.
          APPEND VALUE #( %tky = ls_current_hdr_1-%tky )
             TO failed-header.

          APPEND VALUE #( %tky = ls_current_hdr_1-%tky
                          %element-kunnr = if_abap_behv=>mk-on
                          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                        text = 'Currency is blank' )
                         ) TO reported-header.


        ENDIF.

      ENDLOOP.
*


    ENDIF.

*
  ENDMETHOD.

*  METHOD set_vbeln .
*    DATA: lo_service TYPE REF TO zif_salesdoc_numbering.
*    lo_service = NEW zcl_salesdoc_numbering( ).
*
*    " 1) Read only what we need from the RAP buffer (latest user input)
*    READ ENTITIES OF zso_i_hdr IN LOCAL MODE
*    ENTITY Header
*    FIELDS ( Vbeln ) WITH CORRESPONDING #( keys )
*    RESULT DATA(lt_current_hdr).
*
*    LOOP AT lt_current_hdr INTO DATA(ls_current_hdr).
*
*      IF ls_current_hdr-Vbeln IS INITIAL.
*
*            TRY.
*                ls_current_hdr-vbeln = lo_service->get_next_number( ).
*              CATCH cx_number_ranges inTO daTA(lx_err).
*
*                   APPEND VALUE #( %tky = ls_current_hdr-%tky
*                                   %element-vbeln = if_abap_behv=>mk-on
*                                   %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
*                                                                 text = lx_err->get_text( ) )
*                                  ) TO reported-header.
*
*
*
*
*
*            ENDTRY.
*
*
*
*        IF  ls_current_hdr-Vbeln IS NOT INITIAL.
*
*          MODIFY ENTITIES OF zso_i_hdr IN LOCAL MODE
*          ENTITY Header
*          UPDATE FIELDS ( Vbeln )
*          WITH VALUE #( ( %tky = ls_current_hdr-%tky
*                          Vbeln = ls_current_hdr-Vbeln ) ).
*
*
*
*
*        ENDIF.
*
*      ENDIF.
*    ENDLOOP.
*  ENDMETHOD.

ENDCLASS.

CLASS lhc_Item DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Item RESULT result.

    METHODS calculateTotalAmount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Item~calculateTotalAmount.
    METHODS calculate_netpr_item FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Item~calculate_netpr_item.

ENDCLASS.

CLASS lhc_Item IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD calculateTotalAmount.
  ENDMETHOD.

  METHOD calculate_netpr_item.



    " 1. Identify Parent Headers using the association
    READ ENTITIES OF zso_i_hdr IN LOCAL MODE
      ENTITY Item BY \_ItmToHdr
        all FIELDS
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_headers).

    " 2. Remove duplicates
    SORT lt_headers BY OrderUuid.
    DELETE ADJACENT DUPLICATES FROM lt_headers COMPARING OrderUuid.

    LOOP AT lt_headers ASSIGNING FIELD-SYMBOL(<ls_header>).

      " 3. Read ALL Items for this specific Header (Draft-aware)
      READ ENTITIES OF zso_i_hdr IN LOCAL MODE
        ENTITY Header BY \_HdrtoItem
          FIELDS ( Netwr )
          WITH VALUE #( ( %tky = <ls_header>-%tky ) )
        RESULT DATA(lt_all_items).

      DATA lv_total TYPE zso_i_itm-Netwr.

      " 4. Aggregate the Sum
      lv_total = REDUCE #( INIT val = lv_total
                                      FOR ls_item IN lt_all_items
                                      NEXT val = val + ls_item-Netwr ).

      " 5. Update Header Total Amount
      MODIFY ENTITIES OF zso_i_hdr IN LOCAL MODE
        ENTITY Header
          UPDATE FIELDS ( Netwr )
          WITH VALUE #( ( %tky  = <ls_header>-%tky
                          Netwr = lv_total ) )
        REPORTED DATA(lt_reported)
        FAILED DATA(lt_failed).

      " 6. Pass messages back to framework
      reported = CORRESPONDING #( DEEP lt_reported ).
*      failed   = CORRESPONDING #( DEEP lt_failed ).

    ENDLOOP.





  ENDMETHOD.

ENDCLASS.

CLASS lhc_ScheduleLine DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS validateDeliveryDate FOR VALIDATE ON SAVE
      IMPORTING keys FOR ScheduleLine~validateDeliveryDate.

ENDCLASS.

CLASS lhc_ScheduleLine IMPLEMENTATION.

  METHOD validateDeliveryDate.
  ENDMETHOD.

ENDCLASS.
