library ieee;
use ieee.std_logic_1164.all;
 
entity Dodatni_zadatak_tb is
end Dodatni_zadatak_tb;
 
architecture Test of Dodatni_zadatak_tb is 
 
    component Dodatni_zadatak 
    port(
			iCLK    : in  std_logic;
         iRST    : in  std_logic;
			iSTART  : in  std_logic;
			iSOIL   : in  std_logic_vector(6 downto 0);
		   iWATER  : in  std_logic_vector(6 downto 0);
			iRAIN   : in  std_logic_vector(6 downto 0);
			oPUMP   : out std_logic;
			oERROR  : out std_logic;
		   oNO_WATER : out std_logic;
	  	   oSENSOR : out std_logic;
			oSTATE : out std_logic_vector(4 downto 0);
			oZONE   : out std_logic_vector(6 downto 0)
			  );
    end component;
    
   --Inputs
   signal sCLK   : std_logic := '0';
   signal sRST   : std_logic := '0';
   signal sSTART : std_logic := '0';
   signal sSOIL  : std_logic_vector(6 downto 0) := "0000000";
	signal sWATER : std_logic_vector(6 downto 0) := "0000000";
	signal sRAIN  : std_logic_vector(6 downto 0) := "0000000";
  
 	--Outputs
   signal sPUMP     : std_logic;
   signal sERROR    : std_logic;
	signal sNO_WATER : std_logic;
	signal sSENSOR   : std_logic;
	signal sSTATE    : std_logic_vector(4 downto 0);
	signal sZONE     : std_logic_vector(6 downto 0);
	
   -- Clock period definitions
   constant iCLK_period : time := 10 ns;
 
begin
 
	-- Instantiate the Unit Under Test (UUT)
   uut: Dodatni_zadatak port map (
          iCLK => sCLK,
          iRST => sRST,
          iSTART => sSTART,
          iSOIL => sSOIL,
          iWATER => sWATER,
			 iRAIN => sRAIN,
          oPUMP => sPUMP,
          oERROR => sERROR,
			 oNO_WATER => sNO_WATER,
			 oSENSOR => sSENSOR,
			 oSTATE => sSTATE,
			 oZONE => sZONE);

   -- Clock process definitions
   iCLK_process :process
   begin
		sCLK <= '0';
		wait for iCLK_period/2;
		sCLK <= '1';
		wait for iCLK_period/2;
   end process;
 

   -- Stimulus process
   stim_proc: process
   begin		
      
		sRST <= '1';
		wait for 2.25 * iCLK_period;
		sRST <= '0';
		
      wait;
   end process;

END;