library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.alu_pkg.all;

entity alu is
  port (
    a      : in  std_logic_vector(31 downto 0);
    b      : in  std_logic_vector(31 downto 0);
    op     : in  alu_op_t;
    result : out std_logic_vector(31 downto 0)
  );
end entity alu;

architecture rtl of alu is
begin
  process (all)
    variable shamt : natural range 0 to 31;
  begin
    shamt := to_integer(unsigned(b(4 downto 0)));  -- only lower 5 bits used for shifts

    case op is
      when ALU_ADD  => result <= std_logic_vector(unsigned(a) + unsigned(b));
      when ALU_SUB  => result <= std_logic_vector(unsigned(a) - unsigned(b));
      when ALU_AND  => result <= a and b;
      when ALU_OR   => result <= a or b;
      when ALU_XOR  => result <= a xor b;
      when ALU_SLL  => result <= std_logic_vector(shift_left(unsigned(a), shamt));
      when ALU_SRL  => result <= std_logic_vector(shift_right(unsigned(a), shamt));
      when ALU_SRA  => result <= std_logic_vector(shift_right(signed(a), shamt));
      when ALU_SLT  =>
        result <= (others => '0');
        if signed(a) < signed(b) then
          result(0) <= '1';
        end if;
      when ALU_SLTU =>
        result <= (others => '0');
        if unsigned(a) < unsigned(b) then
          result(0) <= '1';
        end if;
      when others   => result <= (others => '0');
    end case;
  end process;
end architecture rtl;
