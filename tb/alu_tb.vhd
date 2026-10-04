library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu_tb is
end entity alu_tb;

architecture sim of alu_tb is
  signal a      : std_logic_vector(31 downto 0) := (others => '0');
  signal b      : std_logic_vector(31 downto 0) := (others => '0');
  signal op     : std_logic := '0';
  signal result : std_logic_vector(31 downto 0);

  -- apply inputs, wait, compare result with expected value
  procedure check (
    signal a_s  : out std_logic_vector(31 downto 0);
    signal b_s  : out std_logic_vector(31 downto 0);
    signal op_s : out std_logic;
    signal res  : in  std_logic_vector(31 downto 0);
    a_val, b_val : integer;
    op_val       : std_logic;
    expected     : integer
  ) is
  begin
    a_s  <= std_logic_vector(to_signed(a_val, 32));
    b_s  <= std_logic_vector(to_signed(b_val, 32));
    op_s <= op_val;
    wait for 10 ns;
    assert res = std_logic_vector(to_signed(expected, 32))
      report "FAIL: a=" & integer'image(a_val) & " b=" & integer'image(b_val) &
             " op=" & std_logic'image(op_val) &
             " expected=" & integer'image(expected) &
             " got=" & integer'image(to_integer(signed(res)))
      severity error;
  end procedure;

begin
  dut : entity work.alu
    port map (a => a, b => b, op => op, result => result);

  stimulus : process
  begin
    -- addition
    check(a, b, op, result,   5,   7, '0',  12);
    check(a, b, op, result,   0,   0, '0',   0);
    check(a, b, op, result,  -3,   5, '0',   2);
    -- subtraction
    check(a, b, op, result,  10,   3, '1',   7);
    check(a, b, op, result,   3,  10, '1',  -7);
    check(a, b, op, result,  -1,  -1, '1',   0);

    report "ALU test finished";
    wait;
  end process;
end architecture sim;
