library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.alu_pkg.all;

entity alu_tb is
end entity alu_tb;

architecture sim of alu_tb is
  signal a      : std_logic_vector(31 downto 0) := (others => '0');
  signal b      : std_logic_vector(31 downto 0) := (others => '0');
  signal op     : alu_op_t := ALU_ADD;
  signal result : std_logic_vector(31 downto 0);

  signal errors : natural := 0;

  -- apply inputs, wait, compare result with expected value
  procedure check (
    signal a_s   : out std_logic_vector(31 downto 0);
    signal b_s   : out std_logic_vector(31 downto 0);
    signal op_s  : out alu_op_t;
    signal res   : in  std_logic_vector(31 downto 0);
    signal err   : inout natural;
    a_val, b_val : integer;
    op_val       : alu_op_t;
    expected     : integer
  ) is
  begin
    a_s  <= std_logic_vector(to_signed(a_val, 32));
    b_s  <= std_logic_vector(to_signed(b_val, 32));
    op_s <= op_val;
    wait for 10 ns;
    if res /= std_logic_vector(to_signed(expected, 32)) then
      report "FAIL: op=" & to_string(op_val) &
             " a=" & integer'image(a_val) & " b=" & integer'image(b_val) &
             " expected=" & integer'image(expected) &
             " got=" & integer'image(to_integer(signed(res)))
        severity error;
      err <= err + 1;
    end if;
  end procedure;

begin
  dut : entity work.alu
    port map (a => a, b => b, op => op, result => result);

  stimulus : process
  begin
    -- ADD
    check(a, b, op, result, errors,   5,   7, ALU_ADD,  12);
    check(a, b, op, result, errors,  -3,   5, ALU_ADD,   2);
    check(a, b, op, result, errors,  -1,   1, ALU_ADD,   0);   -- overflow wraps to 0
    -- SUB
    check(a, b, op, result, errors,  10,   3, ALU_SUB,   7);
    check(a, b, op, result, errors,   3,  10, ALU_SUB,  -7);
    -- AND / OR / XOR  (12 = 1100, 10 = 1010)
    check(a, b, op, result, errors,  12,  10, ALU_AND,   8);   -- 1000
    check(a, b, op, result, errors,  12,  10, ALU_OR,   14);   -- 1110
    check(a, b, op, result, errors,  12,  10, ALU_XOR,   6);   -- 0110
    check(a, b, op, result, errors,   5,  -1, ALU_XOR,  -6);   -- xor with all ones = NOT
    -- SLL / SRL / SRA
    check(a, b, op, result, errors,   1,   4, ALU_SLL,  16);
    check(a, b, op, result, errors,   1,  33, ALU_SLL,   2);   -- only 5 bits of b: 33 -> 1
    check(a, b, op, result, errors, -16,   2, ALU_SRL, 1073741820);  -- 0x3FFFFFFC
    check(a, b, op, result, errors, -16,   2, ALU_SRA,  -4);   -- sign bit kept
    check(a, b, op, result, errors,  16,   2, ALU_SRA,   4);
    -- SLT / SLTU
    check(a, b, op, result, errors,  -1,   1, ALU_SLT,   1);   -- -1 < 1 (signed)
    check(a, b, op, result, errors,  -1,   1, ALU_SLTU,  0);   -- 0xFFFFFFFF > 1 (unsigned)
    check(a, b, op, result, errors,   1,   2, ALU_SLTU,  1);
    check(a, b, op, result, errors,   2,   2, ALU_SLT,   0);

    if errors = 0 then
      report "ALU test PASSED";
    else
      report "ALU test FAILED: " & integer'image(errors) & " error(s)" severity error;
    end if;
    wait;
  end process;
end architecture sim;
