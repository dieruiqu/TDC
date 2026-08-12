library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library UNISIM;
use UNISIM.vcomponents.all;

library tools;
use tools.Hw_TDC.all;

entity Carry4Chain is
    Generic
    (
        TAPS : integer := 32
    );
    Port 
    (
        CLK    : IN  STD_LOGIC; 
        CYINIT : IN  STD_LOGIC; 
        CO     : OUT STD_LOGIC_VECTOR(TAPS-1 downto 0) 
    );
end Carry4Chain;

architecture behavioral of Carry4Chain is

    constant COLS : integer := ceil_div(real(TAPS), real(ROWS));
    constant REST : integer := rest(real(TAPS), real(ROWS));
    
    signal carry_chain : STD_LOGIC_VECTOR(0 to (ROWS * COLS));
    signal CO_wire     : STD_LOGIC_MATRIX2D(0 to ROWS-1, 0 to COLS-1);
    
    signal col_bridge  : STD_LOGIC_VECTOR(0 to COLS-1);

    -- Atributos de síntesis y conservación
    attribute KEEP : string;
    attribute srl_style : string;
    attribute DONT_TOUCH : string;
    
    attribute KEEP of col_bridge    : signal is "TRUE";
    attribute DONT_TOUCH of CO_wire : signal is "TRUE";
    attribute DONT_TOUCH of CO      : signal is "TRUE";

begin

    carry_chain(0) <= CYINIT;

    GENERATE_CARRY4_COL : for k in 0 to COLS - 1 generate
    begin
        GENERATE_CARRY4_ROW : for j in 0 to get_rows(COLS, REST, k) - 1 generate
            constant cell_idx : integer := k * ROWS + j;
        begin
            
            GEN_ROW_CONN : if (j < get_rows(COLS, REST, k) - 1) generate
            begin
                carry_chain(cell_idx + 1) <= CO_wire(j, k)(3);
            end generate GEN_ROW_CONN;
                    
            GEN_COL_BRIDGE : if (j = 0 and k > 0) generate
            begin
                col_bridge(k) <= CO_wire(ROWS - 1, k - 1)(3);
                carry_chain(cell_idx) <= col_bridge(k);
            end generate GEN_COL_BRIDGE;

            CARRY4_inst : CARRY4_wrapper
            port map 
            (
                CI     => carry_chain(cell_idx), -- Acarreo de entrada
                CYINIT => '0',               
                S      => "1111",            -- Propagación directa
                DI     => "0000",            
                CO     => CO_wire(j, k)      -- Salidas de acarreo (4 bits)  
            );


        end generate GENERATE_CARRY4_ROW;
    end generate GENERATE_CARRY4_COL;
    
    GENERATE_READ_COL : for k in 0 to COLS - 1 generate
    begin
        GENERATE_READ_ROW : for j in 0 to get_rows(COLS, REST, k) - 1 generate
            attribute srl_style of CO_reg : label is "registers";
        begin
            CO_reg : process(CLK) 
            begin
                if rising_edge(CLK) then
                    CO(k*ROWS+j) <= CO_wire(j, k)(3);
                end if;
            end process;
        end generate GENERATE_READ_ROW;
    end generate GENERATE_READ_COL;

end behavioral;
