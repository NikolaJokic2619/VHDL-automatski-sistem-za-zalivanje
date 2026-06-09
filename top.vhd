library IEEE;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity Dodatni_zadatak is
    Port ( 
			  --ULAZI
			  iCLK    : in  std_logic;
           iRST    : in  std_logic;
			  iSTART  : in  std_logic;
			  iSOIL   : in  std_logic_vector(6 downto 0); --0-100%
			  iWATER  : in  std_logic_vector(6 downto 0); --0-100%
			  iRAIN   : in  std_logic_vector(6 downto 0); --0-100%
			  --IZLAZI
			  oPUMP   : out std_logic;
			  oERROR  : out std_logic;
			  oNO_WATER : out std_logic;
			  oSENSOR : out std_logic;
			  oSTATE : out std_logic_vector(4 downto 0); --Izlaz za diode koje pokazuju stanje sistema
			  oZONE   : out std_logic_vector(6 downto 0) --Izlaz broja zone na 7-segmentnom displeju
	);	
end Dodatni_zadatak;

architecture Behavioral of Dodatni_zadatak is
	type tSTATE is (IDLE, MONITOR, ZONE_DECISION, WATERING, WAITING, ERROR, NO_WATER);
	signal sSTATE, sNEXT_STATE : tSTATE;
	
	signal sRAIN : std_logic;
	signal sWATER : std_logic;
	signal sSOIL : std_logic;
	signal sERROR : std_logic;
	signal sALL_OK : std_logic;
	signal sZONE : std_logic_vector(2 downto 0);
	signal sWATERING_CNT : std_logic_vector(6 downto 0);
	signal sWAITING_CNT : std_logic_vector(4 downto 0);
begin
	sRAIN <= '1' when iRAIN > "0110010" else '0';
	sWATER <= '1' when iRAIN > "0110010" else '0';
	sSOIL <= '1' when iRAIN > "0110010" else '0';
	
	sERROR <= '1' when ((sWATERING_CNT > 60 and sZONE /= 1) or (sWATERING_CNT > 120 and sZONE = 1) or (sWAITING_CNT > 60) or (sZONE > 4)) else '0';

	
	process (iRST, iCLK) begin
		if(iRST = '1') then
			sWATERING_CNT <= (others => '0');
		elsif(rising_edge(iCLK)) then
			if(sSTATE = WATERING) then
				if(sZONE = "001") then
					if(sWATERING_CNT = "1110111") then
						sWATERING_CNT <= (others => '0');
					else 
						sWATERING_CNT <= sWATERING_CNT + 1;
					end if;
				else
					if(sWATERING_CNT = "0111011") then
						sWATERING_CNT <= (others => '0');
					else 
						sWATERING_CNT <= sWATERING_CNT + 1;
					end if;
				end if;
			end if;
		end if;
	end process;
	
	process (iRST, iCLK) begin
		if(iRST = '1') then
			sWAITING_CNT <= (others => '0');
		elsif(rising_edge(iCLK)) then
			if(sSTATE = WAITING) then
				if(sWAITING_CNT = "11101") then
					sWAITING_CNT <= (others => '0');
				else
					sWAITING_CNT <= sWAITING_CNT + 1;
				end if;
			end if;
		end if;
	end process;
	
	sALL_OK <= '1' when sRAIN = '0' and sWATER = '1' and sSOIL = '1' else '0';
	
	process (iRST, iCLK) begin
		if(iRST = '1') then
			sZONE <= "000";
		elsif(rising_edge(iCLK)) then
			if(sZONE = "100") then
				sZONE <= "000";
			elsif(sALL_OK = '1' and sSTATE = ZONE_DECISION) then
				sZONE <= sZONE + 1;
			end if;
		end if;
	end process;
	
	--REGISTAR STANJA
	
	process (iCLK, iRST) begin
		if (iRST = '1') then
			sSTATE <= IDLE;
		elsif (rising_edge(iCLK)) then
			sSTATE <= sNEXT_STATE;
		end if;
	end process;
	
	--LOGIKA SLEDECEG STANJA
	
	process (sSTATE, iSTART, sRAIN, sWATER, sSOIL, sZONE, iRST, sWATERING_CNT, sWAITING_CNT) begin
		case (sSTATE) is
				when IDLE => 
					if(iSTART = '1') then
						sNEXT_STATE <= MONITOR;
					else 
						sNEXT_STATE <= IDLE;
					end if;
				when MONITOR =>
					if(sRAIN = '0' and sWATER = '1' and sSOIL = '1') then
						sNEXT_STATE <= ZONE_DECISION;
					elsif(sWATER = '0') then
						sNEXT_STATE <= NO_WATER;
					else
						sNEXT_STATE <= MONITOR;
					end if;
				when ZONE_DECISION =>
					if(sZONE < 5) then
						sNEXT_STATE <= WATERING;
					elsif(sZONE > 4) then
						sNEXT_STATE <= ERROR;
					else
						sNEXT_STATE <= ZONE_DECISION;
					end if;
				when WATERING =>
					if((sWATERING_CNT = 120 and sZONE = 1) or (sWATERING_CNT = 60 and sZONE /= 1)) then
						sNEXT_STATE <= WAITING;
					elsif((sWATERING_CNT > 120 and sZONE = 1) or (sWATERING_CNT > 60 and sZONE /= 1)) then
						sNEXT_STATE <= ERROR;
					else
						sNEXT_STATE <= WATERING;
					end if;
				when WAITING =>
					if(sWAITING_CNT = 30) then
						sNEXT_STATE <= ZONE_DECISION;
					elsif(sZONE = 4) then
						sNEXT_STATE <= IDLE;
					elsif(sWAITING_CNT > 30) then
						sNEXT_STATE <= ERROR;
					else
						sNEXT_STATE <= WAITING;
					end if;
				when NO_WATER =>
					if(sWATER = '1') then
						sNEXT_STATE <= IDLE;
					else 
						sNEXT_STATE <= NO_WATER;
					end if;
				when ERROR =>
					if(iRST = '1') then
						sNEXT_STATE <= IDLE;
					else
						sNEXT_STATE <= ERROR;
					end if;
		end case;
	end process;
	
	--LOGIKA IZLAZA
	
	process(sZONE) begin
    case sZONE is   
		 when "001" => oZONE <= "1001111"; -- 1 
		 when "010" => oZONE <= "0010010"; -- 2 
		 when "011" => oZONE <= "0000110"; -- 3 
		 when "100" => oZONE <= "1001100"; -- 4 
		 when others => oZONE <= "0000000"; --UGASEN
		end case;
	end process;
	
	oSTATE <= "10000" when sSTATE = IDLE else
				  "01000" when sSTATE = MONITOR else
				  "00100" when (sSTATE = WATERING or sSTATE = WAITING or sSTATE = ZONE_DECISION) else
				  "00010" when sSTATE = ERROR else
				  "00001" when sSTATE = NO_WATER else
				  "00000";
				  
	oSENSOR <= '1' when sSTATE = MONITOR or sSTATE = NO_WATER else '0';
	
	oNO_WATER <= sWATER;
	oERROR <= sERROR;
	oPUMP <= '1' when sSTATE = WATERING else '0';
	
end Behavioral;
