# 隔离台架的零交越边沿和确认时标

接线和公开字段见 [板卡接口](板卡接口.md)。在安装 Icarus Verilog 11.0 的环境中运行 `sh bench/run.sh 1`、`sh bench/run.sh 2`、`sh bench/run.sh 3`。脚本将外设来件和握手波形写入 `build/source.vcd`。

`sh bench/run-settle.sh 1`、`sh bench/run-settle.sh 2` 给出跨窗口的旧半周结算回执，以及新窗开始、隔离应答和旧证据保持同一时基的针脚。第二组输入为拒绝或紧停后的未兑现。

Yosys 的离线求解器可通过脚本 bench/check-sat-tool.sh 检查。这个独立保持寄存器只用于核对工具，未包含产品行为。
