-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
Library UNISIM;
use UNISIM.vcomponents.all;

library tools;
use tools.Hw_TDC.all;

entity CARRY4_wrapper is
Port 
(
    CI     : IN  STD_LOGIC;                    -- 1-bit carry cascade input
    CYINIT : IN  STD_LOGIC;                    -- 1-bit carry initialization
    S      : IN  STD_LOGIC_VECTOR(3 downto 0); -- 4-bit carry-MUX select input
    DI     : IN  STD_LOGIC_VECTOR(3 downto 0); -- 4-bit carry-MUX data in
    CO     : OUT STD_LOGIC_VECTOR(3 downto 0)  -- 4-bit carry out
);
end CARRY4_wrapper;

architecture behavioral of CARRY4_wrapper is
    
begin

    CARRY4_inst : CARRY4
    port map 
    (
        CI     => CI,  -- 1-bit carry cascade input
        CYINIT => '0', -- 1-bit carry initialization
        S      => S,   -- 4-bit carry-MUX select input
        DI     => DI,  -- 4-bit carry-MUX data in
        CO     => CO,  -- 4-bit carry out
        O      => open -- 4-bit carry chain XOR data 
    );

end behavioral;
