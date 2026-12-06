library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- Testbench entity (no external ports)
entity TB_TOP is
end TB_TOP;

architecture BEHAVIOR of TB_TOP is

    -- Component declaration for the Unit Under Test (TOP)
    component TOP is
        port(
            CLK            : in  std_logic;
            RST            : in  std_logic;
            SPI_MISO       : in  std_logic;
            MODE           : in  std_logic;

            SPI_CLK        : out std_logic;
            SPI_CS         : out std_logic;
            SPI_MISO_TEST  : out std_logic;
            LED            : out std_logic_vector(15 downto 0);
            XIF            : out std_logic_vector(3 downto 0);
            SSEG           : out std_logic_vector(7 downto 0)
        );
    end component TOP;

    -- Input stimulus signals initialized to default values
    signal CLK           : std_logic := '0';
    signal RST           : std_logic := '0';
    signal SPI_MISO      : std_logic := '0';
    signal MODE          : std_logic := '0';

    -- Output observation signals
    signal SPI_CLK       : std_logic;
    signal SPI_CS        : std_logic;
    signal SPI_MISO_TEST : std_logic;
    signal LED           : std_logic_vector(15 downto 0);
    signal XIF           : std_logic_vector(3 downto 0);
    signal SSEG          : std_logic_vector(7 downto 0);

    -- System clock period: 10 ns (100 MHz)
    constant CLK_PERIOD  : time := 10 ns;

    -- Test frames simulating TMP121 16-bit sensor data:
    -- Format: [15..13] Ignored | [12..7] Integer (0..63) | [6..3] Fractional (x0.0625) | [2..0] Ignored
    constant TRAMA_1     : std_logic_vector(15 downto 0) := "0001010101010000"; -- 42.63 C (Masked HEX: 1550)
    constant TRAMA_2     : std_logic_vector(15 downto 0) := "0000101010101000"; -- 21.31 C (Masked HEX: 0AA8)
    constant TRAMA_3     : std_logic_vector(15 downto 0) := "1011111011101111"; -- 61.81 C (Masked HEX: 1EE8)
    constant TRAMA_4     : std_logic_vector(15 downto 0) := "0101100111010010"; -- 51.63 C (Masked HEX: 19D0)
    constant TRAMA_5     : std_logic_vector(15 downto 0) := "1110011010111101"; -- 13.44 C (Masked HEX: 06B8)

begin

    -- Instantiate the Unit Under Test (UUT)
    uut : TOP
        port map(
            CLK           => CLK,
            RST           => RST,
            SPI_MISO      => SPI_MISO,
            MODE          => MODE,
            SPI_CLK       => SPI_CLK,
            SPI_CS        => SPI_CS,
            SPI_MISO_TEST => SPI_MISO_TEST,
            LED           => LED,
            XIF           => XIF,
            SSEG          => SSEG
        );

    -- Clock generation process (100 MHz square wave, 50% duty cycle)
    clk_proc : process
    begin
        CLK <= '0';
        wait for CLK_PERIOD / 2;
        CLK <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- Initial reset process (active high for 35 ns at startup)
    rst_proc : process
    begin
        RST <= '1';
        wait for 35 ns;
        RST <= '0';
        wait;
    end process;

    -- Main stimulus process: emulates TMP121 SPI serial transmission and toggles display MODE
    stim_proc : process
    begin
        MODE     <= '1';
        SPI_MISO <= '0';
        wait for 50 ns;

        -- 1st frame ("0001010101010000") -> 42.63 C / HEX 1550
        wait until SPI_CS = '0';             -- Wait for SPI chip select activation
        for i in 15 downto 0 loop            -- Transmit 16 bits MSB-first
            SPI_MISO <= TRAMA_1(i);
            if i > 0 then
                wait until falling_edge(SPI_CLK); -- Shift out next bit on SPI_CLK falling edge
            end if;
        end loop;
        wait until SPI_CS = '1';             -- Wait for end of SPI transaction
        SPI_MISO <= '0';

        -- Toggle MODE during wait intervals to verify both display formats
        wait for 1.5 ms;
        MODE <= '0';
        wait for 1.5 ms;
        MODE <= '1';
        wait for 1.5 ms;

        -- 2nd frame ("0000101010101000") -> 21.31 C / HEX 0AA8
        wait until SPI_CS = '0';
        for i in 15 downto 0 loop
            SPI_MISO <= TRAMA_2(i);
            if i > 0 then
                wait until falling_edge(SPI_CLK);
            end if;
        end loop;
        wait until SPI_CS = '1';
        SPI_MISO <= '0';

        -- Switch display mode between reads
        wait for 1.5 ms;
        MODE <= '0';
        wait for 1.5 ms;

        -- 3rd frame ("1011111011101111") -> 61.81 C / HEX 1EE8 (tests masking of ignored bits)
        wait until SPI_CS = '0';
        for i in 15 downto 0 loop
            SPI_MISO <= TRAMA_3(i);
            if i > 0 then
                wait until falling_edge(SPI_CLK);
            end if;
        end loop;
        wait until SPI_CS = '1';
        SPI_MISO <= '0';

        -- Switch display mode twice during idle period
        wait for 1.5 ms;
        MODE <= '1';
        wait for 1.5 ms;
        MODE <= '0';
        wait for 1.5 ms;

        -- 4th frame ("0101100111010010") -> 51.63 C / HEX 19D0
        wait until SPI_CS = '0';
        for i in 15 downto 0 loop
            SPI_MISO <= TRAMA_4(i);
            if i > 0 then
                wait until falling_edge(SPI_CLK);
            end if;
        end loop;
        wait until SPI_CS = '1';
        SPI_MISO <= '0';

        -- Switch display mode before last transaction
        wait for 1.5 ms;
        MODE <= '1';
        wait for 1.5 ms;

        -- 5th frame ("1110011010111101") -> 13.44 C / HEX 06B8
        wait until SPI_CS = '0';
        for i in 15 downto 0 loop
            SPI_MISO <= TRAMA_5(i);
            if i > 0 then
                wait until falling_edge(SPI_CLK);
            end if;
        end loop;
        wait until SPI_CS = '1';
        SPI_MISO <= '0';

        -- Final display mode toggles after last SPI read
        wait for 1.5 ms;
        MODE <= '0';
        wait for 1.5 ms;
        MODE <= '1';

        wait; -- Suspend process indefinitely once all test vectors complete
    end process;

end BEHAVIOR;