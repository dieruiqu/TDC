proc map_and_place_cell {cell_path slice_loc pblock_name label_tag count_ok_var count_err_var} {
    upvar 1 $count_ok_var count_ok
    upvar 1 $count_err_var count_err

    # Buscar la celda en la jerarquía
    set cell_obj [get_cells -quiet $cell_path]

    if {$cell_obj != ""} {
        # Asignar posición física y añadir al Pblock
        set_property LOC $slice_loc $cell_obj
        add_cells_to_pblock [get_pblocks $pblock_name] $cell_obj
        
        puts "OK $label_tag: $cell_path -> $slice_loc"
        incr count_ok
        return 1
    } else {
        puts "ERROR $label_tag: No encontrada celda en ($cell_path)"
        incr count_err
        return 0
    }
}