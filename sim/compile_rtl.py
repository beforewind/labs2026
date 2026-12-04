import sys
import filecmp
import subprocess
import sys
import os


# 主函数
def main():
    rtl_dir = sys.argv[1]  # 参数是上一级目录

    if rtl_dir != r'..':
        tb_file = r'/tb/compliance_test/tinyriscv_soc_tb.v'
    else:
        tb_file = r'/tb/tb_opt/tb_fpga_top.v'

    # iverilog程序
    iverilog_cmd = ['iverilog']
    # 顶层模块
    #iverilog_cmd += ['-s', r'tinyriscv_soc_tb']
    # 编译生成文件
    iverilog_cmd += ['-o', r'out.vvp']
    # 头文件(defines.v)路径
    iverilog_cmd += ['-I', rtl_dir + r'/deps/riscv/core/riscv']
    iverilog_cmd += ['-I', rtl_dir + r'/deps/peripherals/src_v']
    
    # 宏定义，仿真输出文件
    iverilog_cmd += ['-D', r'OUTPUT="signature.output"']
    # testbench文件
    iverilog_cmd.append(rtl_dir + tb_file)
    
    # riscv core
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_alu.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_core.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_csr.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_csr_regfile.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_decode.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_decoder.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_divider.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_exec.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_fetch.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_issue.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_lsu.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_mmu.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_multiplier.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_pipe_ctrl.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_regfile.v')
#    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_xilinx_2r1w.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/core/riscv/riscv_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/riscv_top.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/dcache.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/dcache_axi.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/dcache_axi_axi.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/dcache_core.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/dcache_core_data_ram.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/dcache_core_tag_ram.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/dcache_if_pmem.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/dcache_mux.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/dcache_pmem_mux.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/icache.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/icache_data_ram.v')
    iverilog_cmd.append(rtl_dir + r'/deps/riscv/top_cache_axi/src_v/icache_tag_ram.v')

    iverilog_cmd.append(rtl_dir + r'/deps/verilog-axi/rtl/axi_axil_adapter.v')
    iverilog_cmd.append(rtl_dir + r'/deps/verilog-axi/rtl/axi_axil_adapter_rd.v')
    iverilog_cmd.append(rtl_dir + r'/deps/verilog-axi/rtl/axi_axil_adapter_wr.v')
    iverilog_cmd.append(rtl_dir + r'/deps/verilog-axi/rtl/axi_interconnect.v')
    iverilog_cmd.append(rtl_dir + r'/deps/verilog-axi/rtl/arbiter.v')
    iverilog_cmd.append(rtl_dir + r'/deps/verilog-axi/rtl/priority_encoder.v')
    iverilog_cmd.append(rtl_dir + r'/deps/verilog-axi/rtl/axi_ram.v')

    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/axi4lite_dist.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/core_soc.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/gpio_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/gpio.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/irq_ctrl_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/irq_ctrl.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/spi_lite_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/spi_lite.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/timer_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/timer.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/uart_lite_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/uart_lite.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/spi_lite_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/gpio_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/timer_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/uart_lite_defs.v')
    iverilog_cmd.append(rtl_dir + r'/deps/peripherals/src_v/irq_ctrl_defs.v')

    iverilog_cmd.append(rtl_dir + r'/deps/dbg_bridge/src_v/dbg_bridge.v')
    iverilog_cmd.append(rtl_dir + r'/deps/dbg_bridge/src_v/dbg_bridge_fifo.v')
    iverilog_cmd.append(rtl_dir + r'/deps/dbg_bridge/src_v/dbg_bridge_uart.v')
    iverilog_cmd.append(rtl_dir + r'/hw/soc/axi4lite_axi4_conv.v')
    iverilog_cmd.append(rtl_dir + r'/hw/soc/soc_top.v')
    iverilog_cmd.append(rtl_dir + r'/hw/fpga/opt/pynqz2/fpga_top.v')
    iverilog_cmd.append(rtl_dir + r'/tb/common/uart_rx.v')
    iverilog_cmd.append(rtl_dir + r'/tb/common/uart_tx.v')

    # 编译
    process = subprocess.Popen(iverilog_cmd)
    process.wait(timeout=5)

if __name__ == '__main__':
    sys.exit(main())
