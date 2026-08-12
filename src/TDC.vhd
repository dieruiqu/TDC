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

entity TDC is
	Generic
	(
		DELAY     : real := 22.0e-12;
	    FREQ_CLK  : real := 158.4e6
	);
	Port 
	(
		RST    : IN  STD_LOGIC;
	    CLK    : IN  STD_LOGIC;
	    PULSE  : IN  STD_LOGIC;
	    CO     : OUT STD_LOGIC_VECTOR(floor_div(1.0/FREQ_CLK, DELAY)-1 downto 0)

	);
end TDC;

architecture behavioral of TDC is

	constant TAPS  : integer := floor_div(1.0/FREQ_CLK, DELAY);            
	signal   CO_wire : std_logic_vector(TAPS-1 downto 0);
	signal   CO_reg0 : std_logic_vector(TAPS-1 downto 0);     
	signal   CO_reg1 : std_logic_vector(TAPS-1 downto 0);     
	signal   CO_reg2 : std_logic_vector(TAPS-1 downto 0);
	signal   CO_reg3 : std_logic_vector(TAPS-1 downto 0);     
    signal   CO_reg4 : std_logic_vector(TAPS-1 downto 0);     
    signal   CO_reg5 : std_logic_vector(TAPS-1 downto 0);  
    
    attribute srl_style : string;
    attribute srl_style of CO_reg0 : signal is "register";
    attribute srl_style of CO_reg1 : signal is "register";
    attribute srl_style of CO_reg2 : signal is "register";
    attribute srl_style of CO_reg3 : signal is "register";
    attribute srl_style of CO_reg4 : signal is "register";
    attribute srl_style of CO_reg5 : signal is "register";
    attribute srl_style of CO      : signal is "register";                                                                    

begin

	Carry4Chain_inst : Carry4Chain
    Generic map
    (
        TAPS => TAPS
    )
    Port map
    (
        CLK    => CLK    ,  
        CYINIT => PULSE  , -- 1-bit carry initialization
        CO     => CO_wire  -- 4-bit carry chain XOR data 
    );
    
    process(CLK)
    begin
        if CLK'event and CLK = '1' then
            -- CO_reg0 <= CO_wire;
            -- CO_reg1 <= CO_reg0;
            -- CO_reg2 <= CO_reg1;
            -- CO_reg3 <= CO_reg2;
            -- CO_reg4 <= CO_reg3;
            -- CO_reg5 <= CO_reg4;
            CO <= CO_wire;
        end if;
    end process;

end behavioral;
