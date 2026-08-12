library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package Hw_TDC is

    constant ROWS : integer := 25;

    function clog2   (x : positive) return integer;
    function rest    (a : real; b : real) return integer;
    function ceil_div    (a : real; b : real) return integer;
    function floor_div   (a : real; b : real) return integer;
    function get_rows(COLS : integer; REST : integer; col : integer) return integer;
    
    type STD_LOGIC_MATRIX_TAPS is array (integer range <>) of std_logic_vector(3 downto 0);
    type STD_LOGIC_MATRIX2D is array (integer range <>, integer range <>) of std_logic_vector(3 downto 0);

    component CARRY4_wrapper is
    Port 
    (
        CI     : IN  STD_LOGIC;                    -- 1-bit carry cascade input
        CYINIT : IN  STD_LOGIC;                    -- 1-bit carry initialization
        S      : IN  STD_LOGIC_VECTOR(3 downto 0); -- 4-bit carry-MUX select input
        DI     : IN  STD_LOGIC_VECTOR(3 downto 0); -- 4-bit carry-MUX data in
        CO     : OUT STD_LOGIC_VECTOR(3 downto 0)  -- 4-bit carry out
    );
    end component;

    component Carry4Chain is
    Generic
    (
        TAPS : integer := 32
    );
    Port 
    (
        CLK       : IN  STD_LOGIC;                        -- 1-bit input: High-speed clock
        CYINIT    : IN  STD_LOGIC;                        -- 1-bit carry initialization
        CO        : OUT STD_LOGIC_VECTOR(TAPS-1 downto 0) -- Number of TAPS
    );
    end component;

end package Hw_TDC;

package body Hw_TDC is

    function clog2 (x : positive) return integer is
        variable i : integer := 0;
    begin
        while (2**i < x) loop
            i := i + 1;
        end loop;
        return i;
    end function;
    
    function ceil_div (a : real; b : real) return integer is
        variable integer_div : integer;
    begin
        integer_div := integer(a / b);
        if(real(integer_div)*b < a) then
            return integer_div + 1;
        else
            return integer_div;
        end if;    
    end function;
        
    function floor_div (a : real; b : real) return integer is
        variable integer_div : integer;
    begin
        integer_div := integer(a / b);
        if(real(integer_div)*b < a) then
            return integer_div;
        else
            return integer_div - 1;
        end if;    
    end function;
    
    function rest (a : real; b : real) return integer is
        variable real_div : real;
    begin
        real_div := real(floor_div(a,b));
        return integer(a - (real_div * b));
    end function;
    
    function get_rows(COLS : integer; REST : integer; col : integer) return integer is
    begin
       if col = COLS - 1 then
           return REST;
       else
           return ROWS;
       end if;
    end function;

end package body Hw_TDC;