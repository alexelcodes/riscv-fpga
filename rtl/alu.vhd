library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
  port (
    a      : in std_logic_vector(31 downto 0);
    b      : in std_logic_vector(31 downto 0);
    op     : in std_logic; -- '0' = add, '1' = sub
    result : out std_logic_vector(31 downto 0)
  );
end entity alu;

architecture rtl of alu is
begin
  result <= std_logic_vector(unsigned(a) + unsigned(b)) when op = '0' else
    std_logic_vector(unsigned(a) - unsigned(b));
end architecture rtl;
