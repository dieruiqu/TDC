proc map_and_place_cell {cell_path slice_loc pblock_name label_tag count_ok_var count_err_var} {
    upvar 1 $count_ok_var count_ok
    upvar 1 $count_err_var count_err

    # Buscar la celda en la jerarquía (soporta sub-instancias)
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

# 1. Limpiar y crear el Pblock
if {[get_pblocks -quiet Pblock_CarryMatrix] != ""} {
    delete_pblocks [get_pblocks Pblock_CarryMatrix]
}
create_pblock Pblock_CarryMatrix
puts "=== SCRIPT: Pblock Pblock_CarryMatrix creado ==="

# --- Parámetros de timing y cadena ---
set freq_clk 158.4e6
set t_clk [expr {1.0 / $freq_clk}]
set delay 22e-12

set taps_div [expr {$t_clk / $delay}]
set taps [expr {int(ceil($taps_div))}]

# Filas verticales (24 SLICEs por columna)
set rows 25
set select_rows $rows

# Columnas necesarias
set cols [expr {int(ceil(double($taps) / $rows))}]

# Celdas sobrantes en la última columna
set reminder [expr {$taps - (($cols - 1) * $rows)}]

puts "Taps totales: $taps"
puts "Filas base: $rows"
puts "Columnas totales: $cols"
puts "Filas en última columna: $reminder"

# 2. Configuración del origen y asignación de Grid al Pblock
set origen_x 36
set origen_y_min 0

set y_middle 0; # [expr {int(ceil($rows / 2.0))}]

set x_max [expr {$origen_x + $cols - 1}]
set y_max [expr {$origen_y_min + $rows - 1}]

# Asignar el rango físico de SLICEs al Pblock dinámicamente
resize_pblock [get_pblocks Pblock_CarryMatrix] -add "SLICE_X${origen_x}Y${origen_y_min}:SLICE_X${x_max}Y${y_max}"

set CARRY4_celdas_encontradas 0
set CARRY4_celdas_perdidas 0
set FDRE_celdas_encontradas 0
set FDRE_celdas_perdidas 0
set readCarry_celdas_encontradas 0
set readCarry_celdas_perdidas 0
set LUTS_celdas_encontradas 0
set LUTS_celdas_perdidas 0

set i 0

# 3. Reseteo de propiedades previas en las celdas del TDC
puts "=== Reseteando restricciones previas ==="
foreach cell [get_cells -hierarchical -filter {REF_NAME == CARRY4 || ORIG_REF_NAME == CARRY4 || REF_NAME == FDRE}] {
    reset_property LOC $cell
    reset_property BEL $cell
    # reset_property HU_SET $cell
    reset_property RLOC $cell
}

puts "=== Iniciando mapeo por columnas paralelas ascendentes (Bottom-Up Matrix) ==="

for {set c 0} {$c < $cols} {incr c} {
    set current_x [expr {$origen_x + $c}]
    
    if {$c == ($cols - 1) && $reminder > 0} {
        set select_rows $reminder    
    } else {
        set select_rows $rows
    }
    
    puts "================ Columna \[$c\] (X=$current_x): SUBIENDO (Y=$origen_y_min -> [expr {$origen_y_min + $select_rows - 1}]) ================"
    
    for {set r 0} {$r < $select_rows} {incr r} {
        set current_y [expr {$origen_y_min + $r}]
        set slice_loc "SLICE_X${current_x}Y${current_y}"
        
        # 1. Asignar la celda CARRY4. tipo CARRY4
        set carry_path "Carry4Chain_inst/GENERATE_CARRY4_COL\[$c\].GENERATE_CARRY4_ROW\[$r\].CARRY4_inst/CARRY4_inst"
        map_and_place_cell $carry_path $slice_loc "Pblock_CarryMatrix" "CARRY4" CARRY4_celdas_encontradas CARRY4_celdas_perdidas
        
        # 2. Asignacion de la lectura del bit 3 de los CARRY4 mediante flanco de subida de reloj en el bucle interno. tipo FDRE 
        set read_carry_path "Carry4Chain_inst/GENERATE_READ_COL\[$c\].GENERATE_READ_ROW\[$r\].CO_reg\[$i\]"
        map_and_place_cell $read_carry_path $slice_loc "Pblock_CarryMatrix" "readCarry" readCarry_celdas_encontradas readCarry_celdas_perdidas
        
        # 3. Asignar el Flip-Flop de lectura de los datos de salida (FDRE) en el MISMO SLICE que el CARRY4. tipo FDRE
        set fdre_path "CO_reg\[$i\]"
        map_and_place_cell $fdre_path $slice_loc "Pblock_CarryMatrix" "FDRE" FDRE_celdas_encontradas FDRE_celdas_perdidas
        
        # 4. Asignación del elemento LUT que conecta una celda CARRY4 superior con otra inferior. Esto no está
        # permitido, por lo que se hace necesario particionar el salto de celda CARRY por cada columna. El punto
        # seleccionado para posicionar el elemnto LUT será el punto medio de la columna, para tener un camino 
        # equidistante entre la columna superior y la inferior
        if {$r == ($select_rows - 1)} {
            set lut_bridge_path "Carry4Chain_inst/i_$c"
            set current_y [expr {$origen_y_min + $r}]
            set slice_loc "SLICE_X${current_x}Y${current_y}"
            map_and_place_cell $lut_bridge_path $slice_loc "Pblock_CarryMatrix" "LUT" LUTS_celdas_encontradas LUTS_celdas_perdidas    
        }
        
        incr i
    }
}

# 4. Resumen final
puts "=================== RESUMEN DE MAPEO ==================="
puts "CARRY4 posicionadas con exito : $CARRY4_celdas_encontradas"
puts "CARRY4 perdidas                : $CARRY4_celdas_perdidas"
puts "FDRE   posicionadas con exito : $FDRE_celdas_encontradas"
puts "FDRE   perdidas                : $FDRE_celdas_perdidas"
puts "LUTS   posicionadas con exito : $LUTS_celdas_encontradas"
puts "LUTS   perdidas                : $LUTS_celdas_perdidas"
puts "========================================================"