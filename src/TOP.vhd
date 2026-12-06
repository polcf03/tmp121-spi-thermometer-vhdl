library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity TOP is
    port(
        -- Inputs
        CLK            : in  std_logic;
        RST            : in  std_logic;
        SPI_MISO       : in  std_logic;
        MODE           : in  std_logic;

        -- Outputs
        SPI_CLK        : out std_logic;
        SPI_CS         : out std_logic;
        SPI_MISO_TEST  : out std_logic;
        LED            : out std_logic_vector(15 downto 0);
        XIF            : out std_logic_vector(3 downto 0);
        SSEG           : out std_logic_vector(7 downto 0)
    );
end entity TOP;

architecture behavioral of TOP is

    -- FSM and SPI internal signals
    type TIPUS is (W, R);
    signal ESTAT             : TIPUS;
    signal FSM               : std_logic;
    signal AUX_SPI_CS        : std_logic;
    signal AUX_ESPERA        : std_logic;
    signal AUX_FLC_CNT_SPI   : std_logic_vector(3 downto 0);
    signal AUX_PRESC_ESPERA  : std_logic_vector(25 downto 0);
    signal AUX_PRESC_SPI_CLK : std_logic_vector(13 downto 0);
    signal AUX_SPI_CLK       : std_logic;
    signal FLANC_SPI_CLK     : std_logic;

    signal SR                : std_logic_vector(15 downto 0);
    signal AUX_SR            : std_logic_vector(15 downto 0);

    -- Display prescaler and multiplexing signals
    signal presc             : std_logic_vector(16 downto 0);
    signal presc_enable      : std_logic;
    signal CNT_MUX           : std_logic_vector(1 downto 0);      

    -- Decimal conversion signals
    signal AUX_DESENA        : std_logic_vector(3 downto 0);
    signal AUX_UNITAT_RESTA  : std_logic_vector(5 downto 0);     
    signal AUX_UNITAT        : std_logic_vector(3 downto 0);
    signal AUX_PART_ENTERA   : std_logic_vector(5 downto 0);
    signal AUX_PART_DECIMAL  : std_logic_vector(3 downto 0);      
    signal AUX_DECIMALS      : std_logic_vector(7 downto 0);

    -- HEX configuration and display output signals
    signal Hex_0             : std_logic_vector(3 downto 0);
    signal Hex_1             : std_logic_vector(3 downto 0);
    signal Hex_2             : std_logic_vector(3 downto 0);
    signal Hex_3             : std_logic_vector(3 downto 0);
    signal AUX_MASCARA       : std_logic_vector(15 downto 0);
    signal SEL_MODE_MUX      : std_logic_vector(2 downto 0);
    signal XIFRA_ACT         : std_logic_vector(3 downto 0);
    signal DP_ACT            : std_logic;                         
    signal XIF_AUX           : std_logic_vector(3 downto 0);
    signal SSEG_AUX          : std_logic_vector(7 downto 0);

begin

-- FSM (Read/Wait)
    process(CLK)
    begin
        if (CLK = '1' and CLK'event) then
            if (RST = '1') then
                ESTAT           <= W;
                AUX_FLC_CNT_SPI <= (others => '0');
            else
                case ESTAT is
                    when W =>
                        if (AUX_ESPERA = '1') then
                            ESTAT <= R;
                        end if;
                    when R =>
                        if (FLANC_SPI_CLK = '1') then
                            if (AUX_FLC_CNT_SPI = 15) then
                                ESTAT           <= W;
                                AUX_FLC_CNT_SPI <= (others => '0');
                            else
                                AUX_FLC_CNT_SPI <= AUX_FLC_CNT_SPI + 1;
                            end if;
                        end if;
                end case;
            end if;
        end if;
    end process;

    with ESTAT select
        FSM <= '1' when R,
               '0' when others;

-- Prescaler (SPI_CLK)
    process(CLK)
    begin
        if (CLK = '1' and CLK'event) then
            if (RST = '1' or FSM = '0') then
                AUX_PRESC_SPI_CLK <= (others => '0');
            elsif (AUX_PRESC_SPI_CLK = 9999) then
                AUX_PRESC_SPI_CLK <= (others => '0');
            else
                AUX_PRESC_SPI_CLK <= AUX_PRESC_SPI_CLK + 1;
            end if;
        end if;
    end process;

    AUX_SPI_CLK   <= '0' when (FSM = '1' and AUX_PRESC_SPI_CLK < 4999) else '1';
    FLANC_SPI_CLK <= '1' when (FSM = '1' and AUX_PRESC_SPI_CLK = 5000) else '0';

-- Prescaler (Wait)
    process(CLK)
    begin
        if (CLK'event and CLK = '1') then
            if (RST = '1') then
                AUX_PRESC_ESPERA <= (others => '0');
            elsif (FSM = '0') then
                if (AUX_PRESC_ESPERA = 49999) then --49999999
                    AUX_PRESC_ESPERA <= (others => '0');
                else
                    AUX_PRESC_ESPERA <= AUX_PRESC_ESPERA + 1;
                end if;
            end if;
        end if;
    end process;

    AUX_ESPERA <= '1' when (AUX_PRESC_ESPERA = 49999 and FSM = '0') else '0'; --49999999
    AUX_SPI_CS <= '0' when (FSM = '1') else '1';

-- Shift Register
    process(CLK)
    begin
        if (CLK = '1' and CLK'event) then
            if (RST = '1') then
                SR <= (others => '0');
            elsif (FSM = '1' and FLANC_SPI_CLK = '1') then
                SR <= SR(14 downto 0) & SPI_MISO;
            end if;
        end if;
    end process;
    AUX_SR <= SR;

-- Hexadecimal
    AUX_MASCARA <= AUX_SR and "0001111111111000";

    Hex_0 <= AUX_MASCARA(3 downto 0);
    Hex_1 <= AUX_MASCARA(7 downto 4);
    Hex_2 <= AUX_MASCARA(11 downto 8);
    Hex_3 <= AUX_MASCARA(15 downto 12);

-- Decimal conversion
	AUX_PART_ENTERA  <= AUX_MASCARA(12 downto 7);
	AUX_PART_DECIMAL <= AUX_MASCARA(6 downto 3);

	-- Tens calculation
		AUX_DESENA <= "0110" when (AUX_PART_ENTERA >= 60) else
					"0101" when (AUX_PART_ENTERA >= 50) else
					"0100" when (AUX_PART_ENTERA >= 40) else
					"0011" when (AUX_PART_ENTERA >= 30) else
					"0010" when (AUX_PART_ENTERA >= 20) else
					"0001" when (AUX_PART_ENTERA >= 10) else
					"0000";

	-- Units calculation
		with AUX_DESENA select
			AUX_UNITAT_RESTA <= AUX_PART_ENTERA - 60 when "0110",
							AUX_PART_ENTERA - 50 when "0101",
							AUX_PART_ENTERA - 40 when "0100",
							AUX_PART_ENTERA - 30 when "0011",
							AUX_PART_ENTERA - 20 when "0010",
							AUX_PART_ENTERA - 10 when "0001",
							AUX_PART_ENTERA      when others;

		AUX_UNITAT <= AUX_UNITAT_RESTA(3 downto 0);

    with AUX_PART_DECIMAL select
        AUX_DECIMALS <= "00000000" when "0000", -- 0.00 -> .00
                        "00000110" when "0001", -- 0.0625 -> .06
                        "00010011" when "0010", -- 0.1250 -> .13
                        "00011001" when "0011", -- 0.1875 -> .19
                        "00100101" when "0100", -- 0.2500 -> .25
                        "00110001" when "0101", -- 0.3125 -> .31
                        "00111000" when "0110", -- 0.3750 -> .38
                        "01000100" when "0111", -- 0.4375 -> .44
                        "01010000" when "1000", -- 0.5000 -> .50
                        "01010110" when "1001", -- 0.5625 -> .56
                        "01100011" when "1010", -- 0.6250 -> .63
                        "01101001" when "1011", -- 0.6875 -> .69
                        "01110101" when "1100", -- 0.7500 -> .75
                        "10000001" when "1101", -- 0.8125 -> .81
                        "10001000" when "1110", -- 0.8750 -> .88
                        "10010100" when others; -- 0.9375 -> .94

-- Display Prescaler
	process(CLK)
	begin
		if (CLK'event and CLK = '1') then
			if (RST = '1') then
				presc <= (others => '0');
			elsif (presc = 99) then    --99999
				presc <= (others => '0');
			else
				presc <= presc + 1;
			end if;
		end if;
	end process;
	presc_enable <= '1' when (presc = 99) else '0';

-- Multiplexer
	process(CLK)
	begin
		if (CLK = '1' and CLK'event) then
			if (RST = '1') then
				CNT_MUX <= (others => '0');
			elsif (presc_enable = '1') then
				CNT_MUX <= CNT_MUX + 1;
			end if;
		end if;
	end process;

    with CNT_MUX select                      
        XIF_AUX <= "0111" when "00",       
                   "1011" when "01",       
                   "1101" when "10",          
                   "1110" when others;    

-- Mode
    SEL_MODE_MUX <= MODE & CNT_MUX;

    with SEL_MODE_MUX select
        XIFRA_ACT <= Hex_3 when "000",  
                     Hex_2 when "001",
                     Hex_1 when "010",
                     Hex_0 when "011",  
                     AUX_DESENA when "100",  
                     AUX_UNITAT when "101", 
                     AUX_DECIMALS(7 downto 4) when "110",  
                     AUX_DECIMALS(3 downto 0) when others; 
    DP_ACT <= '0' when (SEL_MODE_MUX = "101") else '1';

-- Decoder
    with XIFRA_ACT select
        SSEG_AUX(7 downto 1) <= "0000001" when "0000", -- 0
                                "1001111" when "0001", -- 1
                                "0010010" when "0010", -- 2
                                "0000110" when "0011", -- 3
                                "1001100" when "0100", -- 4
                                "0100100" when "0101", -- 5
                                "0100000" when "0110", -- 6
                                "0001111" when "0111", -- 7
                                "0000000" when "1000", -- 8
                                "0000100" when "1001", -- 9
                                "0001000" when "1010", -- A
                                "1100000" when "1011", -- b
                                "0110001" when "1100", -- C
                                "1000010" when "1101", -- d
                                "0110000" when "1110", -- E
                                "0111000" when "1111", -- F
                                "1111111" when others;
    SSEG_AUX(0) <= DP_ACT;

-- Outputs
    SPI_CLK       <= AUX_SPI_CLK;
    SPI_CS        <= AUX_SPI_CS;
    SPI_MISO_TEST <= SPI_MISO;
    LED           <= "000" & AUX_SR(12 downto 3) & "000";
    XIF           <= XIF_AUX;
    SSEG          <= SSEG_AUX;

end architecture behavioral;