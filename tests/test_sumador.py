# tests/test_sumador.py — Tests de cocotb para el sumador
import random
from pathlib import Path

import cocotb
from cocotb.triggers import Timer
from cocotb_tools.runner import get_runner


@cocotb.test()
async def casos_basicos(dut):
    """Algunos casos conocidos, incluido el desbordamiento."""
    for a, b in [(0, 0), (7, 9), (200, 55), (255, 255)]:
        dut.a.value = a
        dut.b.value = b
        await Timer(1, unit="ns")
        assert dut.suma.value == a + b, f"{a} + {b} = {int(dut.suma.value)}"


@cocotb.test()
async def casos_aleatorios(dut):
    """100 sumas con operandos aleatorios."""
    for _ in range(100):
        a = random.randint(0, 255)
        b = random.randint(0, 255)
        dut.a.value = a
        dut.b.value = b
        await Timer(1, unit="ns")
        assert dut.suma.value == a + b, f"{a} + {b} = {int(dut.suma.value)}"


def test_sumador():
    """Punto de entrada para pytest: compila el diseño y lanza los tests."""
    raiz = Path(__file__).resolve().parent.parent
    runner = get_runner("icarus")
    runner.build(
        sources=[raiz / "sumador.v"],
        hdl_toplevel="sumador",
        build_dir=raiz / "sim_build",
        timescale=("1ns", "1ps"),
    )
    runner.test(
        hdl_toplevel="sumador",
        test_module="test_sumador",
        test_dir=Path(__file__).resolve().parent,
    )
