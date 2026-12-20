library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- RV32I register file: 32 x 32-bit, two read ports, one write port.
-- Reads are combinational, write happens on the rising clock edge.
-- x0 is hard-wired to zero: writes to address 0 are ignored.
entity regfile is
  port (
    clk      : in  std_logic;
    -- read port 1
    rs1_addr : in  std_logic_vector(4 downto 0);
    rs1_data : out std_logic_vector(31 downto 0);
    -- read port 2
    rs2_addr : in  std_logic_vector(4 downto 0);
    rs2_data : out std_logic_vector(31 downto 0);
    -- write port
    we       : in  std_logic;
    rd_addr  : in  std_logic_vector(4 downto 0);
    rd_data  : in  std_logic_vector(31 downto 0)
  );
end entity regfile;

architecture rtl of regfile is
  type regs_t is array (0 to 31) of std_logic_vector(31 downto 0);
  signal regs : regs_t := (others => (others => '0'));  -- all registers start at 0
begin
  -- write: only on the clock edge, only when we = '1', never to x0
  write_port : process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' and unsigned(rd_addr) /= 0 then
        regs(to_integer(unsigned(rd_addr))) <= rd_data;
      end if;
    end if;
  end process;

  -- read: no clock, output follows the address right away
  rs1_data <= regs(to_integer(unsigned(rs1_addr)));
  rs2_data <= regs(to_integer(unsigned(rs2_addr)));
end architecture rtl;
