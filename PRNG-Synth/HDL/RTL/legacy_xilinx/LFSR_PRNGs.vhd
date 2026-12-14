----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/10/2017 10:54:17 AM
-- Design Name: 
-- Module Name: LFSR_PRNGs - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity LFSR_PRNGs is
	 Generic (size : integer; start : integer);
    Port ( CLK : in STD_LOGIC;
           EN : in STD_LOGIC;
           OUTPUT : out STD_LOGIC_VECTOR (size-1 downto 0));
end LFSR_PRNGs;

architecture Behavioral of LFSR_PRNGs is

component LFSR_PRNG is
	 Generic (SELCONFIG : integer);
    Port ( CLK : in STD_LOGIC;
           EN : in STD_LOGIC;
           OUTPUT : out STD_LOGIC);
end component;

begin

    LFSRs : FOR I IN 0 TO size-1 GENERATE
        LFSR_instX : LFSR_PRNG 
		  Generic Map (I + start)
		  Port Map (CLK, EN, OUTPUT(I));
    END GENERATE;

end Behavioral;
