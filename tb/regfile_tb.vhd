library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity regfile_tb is
end entity regfile_tb;

architecture sim of regfile_tb is
  constant CLK_PERIOD : time := 10 ns;

  signal clk      : std_logic := '0';
  signal rs1_addr : std_logic_vector(4 downto 0)  := (others => '0');
  signal rs2_addr : std_logic_vector(4 downto 0)  := (others => '0');
  signal rs1_data : std_logic_vector(31 downto 0);
  signal rs2_data : std_logic_vector(31 downto 0);
  signal we       : std_logic := '0';
  signal rd_addr  : std_logic_vector(4 downto 0)  := (others => '0');
  signal rd_data  : std_logic_vector(31 downto 0) := (others => '0');

  signal fail   : std_logic := '0';   -- '1' while a check fails (visible in Surfer)
  signal errors : natural := 0;
  signal checks : natural := 0;
  signal done   : boolean := false;   -- stops the clock at the end
begin
  dut : entity work.regfile
    port map (clk => clk,
              rs1_addr => rs1_addr, rs1_data => rs1_data,
              rs2_addr => rs2_addr, rs2_data => rs2_data,
              we => we, rd_addr => rd_addr, rd_data => rd_data);

  -- clock: 10 ns period, runs until done
  clk_gen : process
  begin
    while not done loop
      clk <= '0'; wait for CLK_PERIOD / 2;
      clk <= '1'; wait for CLK_PERIOD / 2;
    end loop;
    wait;
  end process;

  stimulus : process
    -- write one register: set inputs, wait for the rising edge, then turn we off
    procedure write_reg (addr : natural; value : integer) is
    begin
      rd_addr <= std_logic_vector(to_unsigned(addr, 5));
      rd_data <= std_logic_vector(to_signed(value, 32));
      we      <= '1';
      wait until rising_edge(clk);
      wait for 1 ns;
      we      <= '0';
    end procedure;

    -- compare one value with the expected one, print one line
    procedure compare (port_name : string; addr : natural;
                       got_v : std_logic_vector; expected : integer; note : string) is
      variable got : integer;
    begin
      got := to_integer(signed(got_v));
      checks <= checks + 1;
      if got = expected then
        report "OK    " & port_name & "  x" & integer'image(addr) &
               " = " & integer'image(got) & "   -- " & note;
      else
        fail   <= '1';
        errors <= errors + 1;
        report "FAIL  " & port_name & "  x" & integer'image(addr) &
               " = " & integer'image(got) & "  expected=" & integer'image(expected) &
               "   -- " & note
          severity error;
      end if;
      wait for 0 ns;  -- let checks/errors update before the next compare
    end procedure;

    -- read two registers at the same time and check both ports
    procedure check_read (a1 : natural; exp1 : integer;
                          a2 : natural; exp2 : integer; note : string) is
    begin
      fail     <= '0';
      rs1_addr <= std_logic_vector(to_unsigned(a1, 5));
      rs2_addr <= std_logic_vector(to_unsigned(a2, 5));
      wait for 1 ns;  -- read is combinational, no clock needed
      compare("rs1", a1, rs1_data, exp1, note);
      compare("rs2", a2, rs2_data, exp2, note);
      wait for 1 ns;
    end procedure;
  begin
    wait for 2 ns;

    check_read(5, 0, 31, 0, "registers start at 0");

    write_reg(1, 5);
    write_reg(2, -7);
    check_read(1, 5, 2, -7, "two different registers on two ports");
    check_read(2, -7, 1, 5, "same registers, ports swapped");
    check_read(1, 5, 1, 5, "same register on both ports");

    write_reg(31, -1);
    check_read(31, -1, 0, 0, "last register x31 = 0xFFFFFFFF");

    write_reg(0, 123);
    check_read(0, 0, 0, 0, "write to x0 ignored, x0 stays 0");

    -- we = '0': clock edge comes, but nothing is written
    rd_addr <= std_logic_vector(to_unsigned(1, 5));
    rd_data <= std_logic_vector(to_signed(99, 32));
    wait until rising_edge(clk);
    wait for 1 ns;
    check_read(1, 5, 2, -7, "we = 0, x1 not overwritten");

    -- write is synchronous: new value appears only after the rising edge
    wait until falling_edge(clk);
    rs1_addr <= std_logic_vector(to_unsigned(3, 5));
    rd_addr  <= std_logic_vector(to_unsigned(3, 5));
    rd_data  <= std_logic_vector(to_signed(42, 32));
    we       <= '1';
    wait for 1 ns;
    check_read(3, 0, 1, 5, "before the edge x3 is still 0");
    wait until rising_edge(clk);
    wait for 1 ns;
    we <= '0';
    check_read(3, 42, 1, 5, "after the edge x3 = 42");

    wait for 1 ns;
    if errors = 0 then
      report "Register file test PASSED (" & integer'image(checks) & "/" & integer'image(checks) & ")";
    else
      report "Register file test FAILED: " & integer'image(errors) & " of " & integer'image(checks) & " checks"
        severity error;
    end if;
    done <= true;
    wait;
  end process;
end architecture sim;
