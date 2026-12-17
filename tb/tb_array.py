import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ClockCycles

import random


ROWS = 2
COLS = 2
DATA_WIDTH = 8
ACC_WIDTH = 24

def arr_expected(A, B):
    rows_A, cols_A = len(A), len(A[0])
    rows_B, cols_B = len(B), len(B[0])
    
    if cols_A != rows_B:
        raise ValueError("Incompatible dimensions for matrix multiplication")
        
    # Initialize result matrix with zeros
    result = [[0 for _ in range(cols_B)] for _ in range(rows_A)]
    
    for i in range(rows_A):
        for j in range(cols_B):
            for k in range(cols_A):
                result[i][j] += A[i][k] * B[k][j]
                
    return result


def pack(values, width):
    """Combine a list into one number, with values[0] in the lowest bits."""
    mask = (1 << width) - 1
    number = 0
    for i, v in enumerate(values):
        number |= (v & mask) << (i * width)
    return number


def unpack(bits, width, count):
    """Split a cocotb value into a list of signed numbers."""
    return [bits[(i + 1) * width - 1 : i * width].to_signed() for i in range(count)]


def skewed_inputs(A, t):
    """Row inputs for cycle t: row r is r cycles behind row 0."""
    inputs = []
    for r in range(ROWS):
        i = t - r
        if 0 <= i < len(A):
            inputs.append(A[i][r])
        else:
            inputs.append(0)
    return inputs


async def reset_dut(dut):
    dut.reset.value = 1
    dut.load.value = 0
    dut.a_in.value = 0
    dut.w_in.value = 0
    await ClockCycles(dut.clk, 2)
    await FallingEdge(dut.clk)
    dut.reset.value = 0

async def load_weights(dut, W):
    dut.load.value = 1
    dut.w_in.value = pack([w for row in W for w in row], DATA_WIDTH)
    await FallingEdge(dut.clk)
    dut.load.value = 0


async def run_matmul(dut, A, W):
    """Load W, stream A, and return the captured A x W."""
    await load_weights(dut, W)

    result = [[None] * COLS for _ in range(len(A))]

    for t in range(len(A) + ROWS + COLS):
        # 1. Read the outputs that belong to this cycle
        y = unpack(dut.y_out.value, ACC_WIDTH, COLS)
        for c in range(COLS):
            i = t - (ROWS + 1) - c
            if 0 <= i < len(A):
                result[i][c] = y[c]

        # 2. Drive the inputs for this cycle
        dut.a_in.value = pack(skewed_inputs(A, t), DATA_WIDTH)
        await FallingEdge(dut.clk)

    return result


async def check_matmul(dut, A, W):
    got = await run_matmul(dut, A, W)
    expected = arr_expected(A, W)
    assert got == expected, f"A={A} W={W}: got {got}, expected {expected}"


@cocotb.test
async def test_example(dut):
    Clock(dut.clk, 10, unit="ns").start()
    await reset_dut(dut)
    await check_matmul(dut, [[1, 2], [3, 4]], [[5, 6], [7, 8]])


@cocotb.test
async def test_identity(dut):
    Clock(dut.clk, 10, unit="ns").start()
    await reset_dut(dut)
    await check_matmul(dut, [[1, -2], [-128, 127]], [[1, 0], [0, 1]])


@cocotb.test
async def test_random(dut):
    Clock(dut.clk, 10, unit="ns").start()
    await reset_dut(dut)
    for _ in range(100):
        n = random.randint(1, 10)
        A = [[random.randint(-128, 127) for _ in range(ROWS)] for _ in range(n)]
        W = [[random.randint(-128, 127) for _ in range(COLS)] for _ in range(ROWS)]
        await check_matmul(dut, A, W)