library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.alu_pkg.all;

entity alu_tb is
end entity alu_tb;

architecture sim of alu_tb is
  -- operation names for waveforms (AND, OR, SLL... are VHDL keywords, hence the OP_ prefix)
  type op_name_t is (OP_ADD, OP_SUB, OP_AND, OP_OR, OP_XOR,
                     OP_SLL, OP_SRL, OP_SRA, OP_SLT, OP_SLTU, OP_UNKNOWN);

  function to_name (op : alu_op_t) return op_name_t is
  begin
    case op is
      when ALU_ADD  => return OP_ADD;
      when ALU_SUB  => return OP_SUB;
      when ALU_AND  => return OP_AND;
      when ALU_OR   => return OP_OR;
      when ALU_XOR  => return OP_XOR;
      when ALU_SLL  => return OP_SLL;
      when ALU_SRL  => return OP_SRL;
      when ALU_SRA  => return OP_SRA;
      when ALU_SLT  => return OP_SLT;
      when ALU_SLTU => return OP_SLTU;
      when others   => return OP_UNKNOWN;
    end case;
  end function;

  -- operation name as text for terminal output, e.g. "SLTU"
  function to_text (op : alu_op_t) return string is
    constant s : string := op_name_t'image(to_name(op));  -- e.g. "op_sltu"
    variable r : string(1 to 4) := (others => ' ');
  begin
    for i in 4 to s'length loop
      r(i - 3) := character'val(character'pos(s(i)) - 32);  -- to upper case
    end loop;
    return r;
  end function;

  signal a       : std_logic_vector(31 downto 0) := (others => '0');
  signal b       : std_logic_vector(31 downto 0) := (others => '0');
  signal op      : alu_op_t := ALU_ADD;
  signal result  : std_logic_vector(31 downto 0);

  signal op_name : op_name_t;            -- operation name shown in Surfer
  signal fail    : std_logic := '0';     -- '1' while a check fails (visible in Surfer)
  signal errors  : natural := 0;
  signal checks  : natural := 0;

  -- apply inputs, wait, compare result with expected value, print one line
  procedure check (
    signal a_s   : out std_logic_vector(31 downto 0);
    signal b_s   : out std_logic_vector(31 downto 0);
    signal op_s  : out alu_op_t;
    signal res   : in  std_logic_vector(31 downto 0);
    signal fail_s: out std_logic;
    signal err   : inout natural;
    signal cnt   : inout natural;
    a_val, b_val : integer;
    op_val       : alu_op_t;
    expected     : integer;
    note         : string
  ) is
    variable got : integer;
  begin
    a_s  <= std_logic_vector(to_signed(a_val, 32));
    b_s  <= std_logic_vector(to_signed(b_val, 32));
    op_s <= op_val;
    wait for 10 ns;
    got := to_integer(signed(res));
    cnt <= cnt + 1;
    if got = expected then
      fail_s <= '0';
      report "OK    " & to_text(op_val) &
             "  a=" & integer'image(a_val) & "  b=" & integer'image(b_val) &
             "  result=" & integer'image(got) & "   -- " & note;
    else
      fail_s <= '1';
      err <= err + 1;
      report "FAIL  " & to_text(op_val) &
             "  a=" & integer'image(a_val) & "  b=" & integer'image(b_val) &
             "  result=" & integer'image(got) &
             "  expected=" & integer'image(expected) & "   -- " & note
        severity error;
    end if;
  end procedure;

begin
  dut : entity work.alu
    port map (a => a, b => b, op => op, result => result);

  op_name <= to_name(op);

  stimulus : process
  begin
    check(a, b, op, result, fail, errors, checks,   5,   7, ALU_ADD,   12, "5 + 7");
    check(a, b, op, result, fail, errors, checks,  -3,   5, ALU_ADD,    2, "-3 + 5");
    check(a, b, op, result, fail, errors, checks,  -1,   1, ALU_ADD,    0, "0xFFFFFFFF + 1 wraps to 0");

    check(a, b, op, result, fail, errors, checks,  10,   3, ALU_SUB,    7, "10 - 3");
    check(a, b, op, result, fail, errors, checks,   3,  10, ALU_SUB,   -7, "3 - 10, negative result");

    check(a, b, op, result, fail, errors, checks,  12,  10, ALU_AND,    8, "1100 and 1010 = 1000");
    check(a, b, op, result, fail, errors, checks,  12,  10, ALU_OR,    14, "1100 or 1010 = 1110");
    check(a, b, op, result, fail, errors, checks,  12,  10, ALU_XOR,    6, "1100 xor 1010 = 0110");
    check(a, b, op, result, fail, errors, checks,   5,  -1, ALU_XOR,   -6, "xor with all ones = invert bits");

    check(a, b, op, result, fail, errors, checks,   1,   4, ALU_SLL,   16, "1 << 4");
    check(a, b, op, result, fail, errors, checks,   1,  33, ALU_SLL,    2, "only 5 bits of b used: 33 -> 1");
    check(a, b, op, result, fail, errors, checks, -16,   2, ALU_SRL, 1073741820, "logical: zeros shifted in (0x3FFFFFFC)");
    check(a, b, op, result, fail, errors, checks, -16,   2, ALU_SRA,   -4, "arithmetic: sign kept, -16 / 4");
    check(a, b, op, result, fail, errors, checks,  16,   2, ALU_SRA,    4, "16 / 4");

    check(a, b, op, result, fail, errors, checks,  -1,   1, ALU_SLT,    1, "-1 < 1 signed -> 1");
    check(a, b, op, result, fail, errors, checks,   2,   2, ALU_SLT,    0, "2 < 2 -> 0");
    check(a, b, op, result, fail, errors, checks,  -1,   1, ALU_SLTU,   0, "0xFFFFFFFF < 1 unsigned -> 0");
    check(a, b, op, result, fail, errors, checks,   1,   2, ALU_SLTU,   1, "1 < 2 unsigned -> 1");

    wait for 1 ns;
    if errors = 0 then
      report "ALU test PASSED (" & integer'image(checks) & "/" & integer'image(checks) & ")";
    else
      report "ALU test FAILED: " & integer'image(errors) & " of " & integer'image(checks) & " checks"
        severity error;
    end if;
    wait;
  end process;
end architecture sim;
