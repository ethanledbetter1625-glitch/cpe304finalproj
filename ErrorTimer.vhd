
-- Nicholas Winowitch 12/2/26
-- This timer tells the controller how long to keep an error message on the display 
-- At 50 MHz, 100,000,000 clock cycles = two seconds because 50,000,000 x 2 seconds 
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ErrorTimer is

generic (
        TICKS : integer := 100000000 -- equals 2 seconds 
    );
port (
	     clk    : in std_logic; -- 50Mhz Clock
		  reset  : in std_logic; -- Will return the timer to the starting condition
		  start  : in std_logic; -- Will signal to the timer to start counting
		  cancel : in std_logic; -- Will stop it early, say you press KEY2 while its active
		  
		  busy   : out std_logic; --Will tell the controller thar the timer is running
		  done   : out std_logic  --Will signal that it is done once the cycle actually finishes
		  
		  );
end entity;
		  
architecture behavioral of ErrorTimer is

        signal counter     : integer range 0 to TICKS - 1 := 0; --We need to signal the counter to keep track of the clock ticks
		  signal operational : std_logic := '0'; -- This signal remembers when the timer is running
		  signal finished    : std_logic := '0'; -- Makes sure that canceling stops the timer from announcing that it is done.
		  signal last_start  : std_logic := '0'; -- Will stop the timer from starting again after it just finished just because the new cycle is still '1'
		  
begin
        busy <= operational;    -- connecting busy with operational so they can run together, telling the controller and also remembering to time.
		  done <= finished; -- connecting done with finished 
		  
process(clk)
begin  
     if rising_edge(clk) then  --only updates the timer when the clk changes from 0 to 1
        last_start <= start; --remebering the previous value
		  finished   <=   '0';

	  if reset = '1' or cancel = '1' then -- if the cancel/reset was pressed or KEY2 pressed
	     counter          <=    0;
		  operational      <=   '0';
		  finished         <=   '0'; -- makes sure everything is not operating
	  
	 elsif operational = '0' then -- if the timer is not running
	  if start = '1' and last_start = '0' then 
	     counter     <= 0;
		  operational <= '1';
	 end if;
	  
	 elsif counter = TICKS - 1 then -- if the counter is completed
	  counter      <=  0;
	  operational  <= '0';
	  finished     <= '1'; -- process is finished and the counter and the operation is complete
	  
	 else 
	  counter <= counter + 1; 
	    end if;
	end if;
 end process; 
end architecture behavioral;