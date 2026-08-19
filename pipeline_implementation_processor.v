Introduction (Pipeline Processor - MIPS32)
- Study MIPS32 ISA (32-bit RISC).
- Instruction types & encoding.
- Steps of instruction execution.
- Pipeline implementation (subset + assumptions).
- Verilog design of pipeline processor.

MIPS32 Quick Overview
- 32 general-purpose 32-bit registers (R0–R31)
  • R0 = constant 0 (read-only)
- Special 32-bit Program Counter (PC)
  • Points to next instruction
- No flag registers (zero, carry, sign, etc.)
- Few addressing modes (register, immediate, register indexed)
  • Only load/store access memory // all other instructions they operate only on cpu registers they cannot use any data directly that a store in memory, we first have to load that register then use it in some computation.
- Memory word size = 32 bits (word-addressable)

MIPS32 Instruction Subset

Load/Store:
- LW R2,124(R8)    → R2 = Mem[R8+124] // [124 -> is an offset] from this memory address read the content of the memory location from the data was loaded into R2
- SW R5,-10(R25)   → Mem[R25-10] = R5
 // a register R5 stored in a memory location where, [ [R25-10] -> these numbers are represented with 2's complement]
SW (Store Word) Flow
1. IF → Fetch instruction from memory.
2. ID → Decode opcode; read R5 (data) & R25 (base).
3. EX → Compute address = R25 + (-10).
4. MEM → Write 32-bit value from R5 into Mem[address].
5. WB → No register write-back (store only affects memory).


Arithmetic/Logic (register operands only):
- ADD R1,R2,R3     → R1 = R2 + R3
- ADD R1,R2,R0     → R1 = R2 + 0
- SUB R12,R10,R8   → R12 = R10 - R8
- AND R20,R1,R5    → R20 = R1 & R5
- OR R11,R5,R6     → R11 = R5 | R6
- MUL R5,R6,R7     → R5 = R6 * R7
- SLT R5,R11,R12   → R5 = 1 if R11 < R12 else 0

MIPS32 Instruction Subset (Immediate, Branch, Jump, Misc)

Immediate Arithmetic/Logic:
- ADDI R1,R2,25   → R1 = R2 + 25
- SUBI R5,R1,150  → R5 = R1 - 150
- SLTI R2,R10,10  → R2 = 1 if R10 < 10 else 0

Branch:
- BEQZ R1,Loop    → Branch if R1 = 0
- BNEQZ R5,Label  → Branch if R5 ≠ 0

Jump:
- J Loop          → Unconditional jump to Loop // not using for a while

Misc:
- HLT             → Halt execution // stop the instruction execution

MIPS Instruction Encoding
- Three formats: R-type(Register), I-type(Intermediate), J-type(jump)
- Each instruction = 32 bits, split into fixed widths and several fields
- Not all fields used by every instruction
- Common field positions → simple decoding

(a) R-type Instruction Encoding

• Here an instruction can use up to three register operands.
  - Two source and one destination.

• In addition, for shift instructions, the number of bits to shift
  can also be specified (we are not considering such instructions here).

  31      26 25      21 20      16 15      11 10       6 5        0
+----------+----------+----------+----------+----------+----------+
|  opcode  |    rs    |    rt    |    rd    |  shamt   |  funct   |
+----------+----------+----------+----------+----------+----------+
     |           |           |           |           |           |
     |           |           |           |           |           +--> Opcode extension
     |           |           |           |           |                (additional functions)
     |           |           |           |           |
     |           |           |           |           +--> Shift amount
     |           |           |           |
     |           |           |           +--> Destination register
     |           |           |
     |           |           +--> Source register 2
     |           |
     |           +--> Source register 1
     |
     +--> 6-bit opcode

Note:
shamt and funct fields are not used here.
these op code tells you what kind of operation this instruction refers to!, bcz we considering small subset of instructions 6 bits are sufficient for us 2^6 = 64 possible instructions

R-type instructions considered with opcode:

+-------------+----------+
| Instruction | Opcode   |
+-------------+----------+
| ADD         | 000000   |
| SUB         | 000001   |
| AND         | 000010   |
| OR          | 000011   |
| SLT         | 000100   |
| MUL         | 000101   |
| HLT         | 111111   |
+-------------+----------+


Example:

SUB   R5, R12, R25

Opcode = 000001
R12    = 01100   (rs)
R25    = 11001   (rt)
R5     = 00101   (rd)
shamt  = 00000
funct  = 000000

Instruction Format:

000001 01100 11001 00101 00000 000000
 opcode   rs    rt    rd   shamt  funct

          SUB
           |
      R12 - R25 -> R5

Hexadecimal Representation: 05992800

// (or) IN FEILD MAPPING

31      26 25      21 20      16 15      11 10       6 5        0
+----------+----------+----------+----------+----------+----------+
|  opcode  |    rs    |    rt    |    rd    |  shamt   |  funct   |
+----------+----------+----------+----------+----------+----------+
| 000001   |  01100   |  11001   |  00101   |  00000   | 000000   |
+----------+----------+----------+----------+----------+----------+
     SUB       R12         R25         R5

(B) -> I-TYPE INSTRUTION ENCODING
contains 16-bit immediate data field
supports one source and one destination register

31      26 25      21 20      16 15                      0
+----------+----------+----------+------------------------+
|  opcode  |    rs    |    rt    |    Immediate Data      |
+----------+----------+----------+------------------------+

ADDI R1, R2, 50

R1 ← R2 + 50

opcode = ADDI opcode
rs     = R2 = 00010
rt     = R1 = 00001
imm    = 50

50₁₀ = 00110010₂

16-bit immediate field:

0000000000110010

+----------+----------+----------+------------------+
|  opcode  |  00010   |  00001   | 0000000000110010 |
+----------+----------+----------+------------------+
      rs        rt          Immediate Data
      R2        R1                50

// one more example:
I-type Instructions (Opcode Mapping)
- LW    → 001000
- SW    → 001001
- ADDI  → 001010
- SUBI  → 001011
- SLTI  → 001100
- BNEQZ → 001101
- BEQZ  → 001110

Example:
LW R20,84(R9)
Binary: 001000 01001 10100 0000000001010100
         LW      R9   R20       offset
Hex   : 21340054 (converted into hexa decimal)

BEQZ R25,Label
Binary: 001110 11001 00000  yyyyyyyyyyyyyyyy
         BEQZ   R25  unused     offset
hex: 3b20YYYY (coverted into hexa decimal)


J-type Instruction Encoding
- Format: [opcode | 26-bit jump address]
- Jump address extended to 28 bits (pad 2 zeros right)
- Fields:
   • opcode (6 bits)
   • immediate jump address (26 bits)
- Example:
   J → opcode = 010000

Addressing Modes in MIPS32
- Register addressing → operand in register (e.g., ADD R1,R2,R3)
- Immediate addressing → constant value used (e.g., ADDI R1,R2,25)
- Base/Indexed addressing → memory address = base + offset (e.g., LW R2,84(R9))
- PC-relative addressing → branch target = PC + offset (e.g., BEQZ R1,Loop)

MIPS32 Instruction Cycle

We divide the instruction execution cycle into five steps:

a) IF : Instruction Fetch // program counter (pc) -> its already having address nxt instruction
b) ID : Instruction Decode / Register Fetch // anticipation -> decodes the opcode
c) EX : Execution / Effective Address Calculation // operates through ALU
d) MEM : Memory Access / Branch Completion // memory to load and store
e) WB : Register Write-back // finally stores in val in LOC, suppose R! -> R2 + R3 the results of r1 stored in register.

We now show the generic micro-instructions carried out in the various steps.

(a) IF : Instruction Fetch

Here the instruction pointed to by PC is fetched from memory, and also the next value of PC is computed.
 Every MIPS32 instruction is of 32 bits.
 Every memory word is of 32 bits and has a unique address.
 For a branch instruction, new value of the PC may be the target address. So PC is not updated in this stage; new value is stored in a register NPC.

IF:
    IR ← Mem[PC];
    NPC ← PC + 1;

For byte addressable memory, PC has to be incremented by 4.

(b) ID : Instruction Decode

- The instruction already fetched in IR is decoded.
  • Opcode is 6 bits (bits 31:26).
  • First source operand rs (bits 25:21).
  • Second source operand rt (bits 20:16).
  • 16-bit immediate data (bits 15:0).

- Decoding is done in parallel with reading the register operands rs and rt.
  • Possible because these fields are in a fixed location in the instruction format.

- Immediate data are sign-extended in a similar way.

ID:
    A ← Reg[rs];
    B ← Reg[rt];
 /*Immediate Value Sign Extension (2’s Complement)

- Immediate field is 16 bits.
- To use in 32-bit datapath, it must be sign-extended.
- Sign extension: replicate the MSB (bit 15) into higher bits.
- Example:
    16-bit immediate: [IR15 .. IR0]
    32-bit extended: {IR15 repeated 16 times, IR15..IR0}

- If IR15 = 0 → positive value, upper bits filled with 0.
- If IR15 = 1 → negative value, upper bits filled with 1.
- This preserves correct 2’s complement representation. */

    Imm  ← (IR15)16 ## IR15..0    // sign-extend 16-bit immediate field, 16 times replication of IR15 and ## -> concatenation
    Imm1 ← (IR25)6  ## IR25..0    // sign-extend 26-bit immediate field

A, B, Imm, Imm1 are temporary registers.


 (c) EX : Execution / Effective Address Computation

- In this step, the ALU is used to perform some calculation.
   • The exact operation depends on the instruction that is already decoded.
   • The ALU operates on operands that have already been prepared in the previous cycle
     (A, B, Imm, etc.).

- Micro-instructions are shown corresponding to the type of instruction.

EX Stage : ALU Operations

Memory Reference:
    ALUOut ← A + Imm
    Example: LW R3, 100(R8)

Register-Register ALU Instruction:
    ALUOut ← A func B
    Example: SUB R2, R5, R12

Register-Immediate ALU Instruction:
    ALUOut ← A func Imm
    Example: SUBI R2, R5, 524

Branch:
    ALUOut ← NPC + Imm
    cond ← (A op 0)
    Example: BEQZ R2, Label   [op is ==]

(d) MEM: Memory Access / Branch Completion

- The only instructions that make use of this step are loads, stores, and branches.
    The load and store instructions access the memory.
    The branch instruction updates PC depending upon the outcome of the branch condition.

Load instruction:
PC ← NPC;
LMD ← Mem[ALUOut];

Store instruction:
PC ← NPC;
Mem[ALUOut] ← B;

Branch instruction:
if (cond) PC ← ALUOut;
else PC ← NPC;

Other instructions:
PC ← NPC;

(e) WB: Register Write Back

- In this step, the result is written back into the register file.
  → Result may come from the ALU.
  → Result may come from the memory system (LOAD instruction).
- The position of the destination register in the instruction word
  depends on the instruction → already known after decoding.

R-type format:
31   26 25 21 20 16 15 11 10  6 5      0
| opcode | rs | rt | rd | shamt | funct |

I-type format:
31    26 25 21 20 16 15             0
| opcode | rs | rt | Immediate Data |

Register‑Register ALU Instruction: // (or) fetch register ALU instruction
Reg[rd] ← ALUOut;

Register‑Immediate ALU Instruction:
Reg[rt] ← ALUOut;
Load Instruction:
Reg[rt] ← LMD;


ADD R2, R5, R10
IF    IR ← Mem[PC];
      NPC ← PC + 1;
ID    A ← Reg[rs];
      B ← Reg[rt];
EX    ALUOut ← A + B;
MEM   PC ← NPC;
WB    Reg[rd] ← ALUOut;

ADDI R2, R5, 150
IF    IR ← Mem[PC];
      NPC ← PC + 1;
ID    A ← Reg[rs]; // A = Reg[rs] = R5
      Imm ← (IR15)16 ## IR15..0
EX    ALUOut ← A + Imm;
MEM   PC ← NPC;
WB    Reg[rt] ← ALUOut; 

LW R2, 200(R6)
IF    IR ← Mem[PC];
      NPC ← PC + 1;
ID    A ← Reg[rs];
      Imm ← (IR15)16 ## IR15..0
EX    ALUOut ← A + Imm;
MEM   PC ← NPC;
      LMD ← Mem[ALUOut];
WB    Reg[rt] ← LMD;

SW R3, 25(R10)
IF    IR ← Mem[PC];
      NPC ← PC + 1;
ID    A ← Reg[rs];
      B ← Reg[rt];
      Imm ← (IR15)16 ## IR15..0
EX    ALUOut ← A + Imm;
MEM   PC ← NPC;
      Mem[ALUOut] ← B;
WB    -

BEQZ R3, Label
IF    IR ← Mem[PC];
      NPC ← PC + 1;
ID    A ← Reg[rs];
      Imm ← (IR15)16 ## IR15..0
EX    ALUOut ← NPC + Imm;
      cond ← (A == 0);
MEM   PC ← NPC;
      if (cond) PC ← ALUOut;
WB    -

BASIC REQUIREMENTS FOR PIPELINING THE MIPS32 DATA PATH
* we should able to start a new instruction every clock cycle
* each of the 5 steps mentioned before (IF, ID, EX, MEM and WB) becomes a pipeline stage
* each stage must finish its execution within one lock cycle

→ [Δ] → [ IF ] → [Δ] → [ ID ] → [Δ] → [ EX ] → [Δ] → [ MEM ] → [Δ] → [ WB ] → [Δ] →
         clock T        clock T        clock T        clock T        clock T

| Stage | Full Name         | What Happens                                                  |
|-------|-------------------|---------------------------------------------------------------|
| IF    | Instruction Fetch | Fetch the instruction from memory using the Program Counter   |
| ID    | Instruction Decode| Decode the instruction; read registers from the register file |
| EX    | Execute           | ALU performs the arithmetic / logic operation                 |
| MEM   | Memory Access     | Read from or write to data memory                             |
| WB    | Write Back        | Write the result back to the destination register             |


## Timing Diagram — How Instructions Overlap // cycle -> clock cycle

```
Cycle:       1     2     3     4     5     6     7    8
---------------------------------------------------------
Instr 1:    IF    ID    EX   MEM    WB
Instr 2:          IF    ID    EX   MEM    WB
Instr 3:                IF    ID    EX   MEM    WB
Instr 4:                      IF    ID    EX   MEM    WB
                                     |     |    |      |
                              iterates iterates iterates iterates
                           (-i) finishes (i+1)  (i+2)     (i+3)



Micro-operations for Pipelined MIPS32

Convention used:
- Most temporary registers required in the data path are included as part of the inter-stage latches.
- IF_ID   : latch stage between IF and ID stages
- ID_EX   : latch stage between ID and EX stages
- EX_MEM  : latch stage between EX and MEM stages
- MEM_WB  : latch stage between MEM and WB stages

Example:
- ID_EX_A → register A implemented as part of the ID_EX latch stage


micro operations for pipeline stage IF
IF_ID_IR  <- MEM [PC]
IF_ID_NPC,PC <- (IF((EX_MEM_IR[OPCODE] == BRANCH) & EX_MEM_COND)
                {EX_MEM_ALUout}
                ELSE {PC + 1});

Micro-operations for Pipeline Stage ID

ID_EX_A   ← Reg[IF_ID_IR[rs]]
ID_EX_B   ← Reg[IF_ID_IR[rt]]
ID_EX_NPC ← IF_ID_NPC
ID_EX_IR  ← IF_ID_IR
ID_EX_Imm ← sign-extend(IF_ID_IR15..0)

Micro-operations for Pipeline Stage EX

EX_MEM_IR      ← ID_EX_IR
EX_MEM_ALUOut  ← ID_EX_A func ID_EX_B        // R-R ALU

EX_MEM_IR      ← ID_EX_IR
EX_MEM_ALUOut  ← ID_EX_A func ID_EX_Imm      // R-M ALU

EX_MEM_IR      ← ID_EX_IR
EX_MEM_ALUOut  ← ID_EX_A + ID_EX_Imm         // Address calculation
EX_MEM_B       ← ID_EX_B

EX_MEM_ALUOut  ← ID_EX_NPC + ID_EX_Imm       // Branch target
EX_MEM_cond    ← (ID_EX_A == 0)              // Branch condition

Micro-operations for Pipeline Stage MEM

ALU
MEM_WB_IR      ← EX_MEM_IR
MEM_WB_ALUOut  ← EX_MEM_ALUOut

LOAD
MEM_WB_IR      ← EX_MEM_IR
MEM_WB_LMD     ← Mem[EX_MEM_ALUOut]

STORE
MEM_WB_IR      ← EX_MEM_IR
Mem[EX_MEM_ALUOut] ← EX_MEM_B

Micro-operations for Pipeline Stage WB

Reg[MEM_WB_IR[rd]] ← MEM_WB_ALUOut    // R-R ALU
Reg[MEM_WB_IR[rt]] ← MEM_WB_ALUOut    // R-M ALU
Reg[MEM_WB_IR[rt]] ← MEM_WB_LMD       // LOAD

Verilog Implementation of MIPS32 Pipeline

- Behavioral Verilog code is used to implement the pipeline.
- Two special 1-bit variables are used:

  HALTED        :: Set after a HLT instruction executes and reaches the WB stage.
  TAKEN_BRANCH  :: Set after the decision to take a branch is known.
                   Required to disable instructions already in the pipeline
                   from making any state changes. // in execution (ex) stage well known to take branch as part of verification

reg HALTED // set after HLT instruction is completed (in wb stage)
reg TAKEN BRANCH // required to disable instructions after branch

module pipe_MIPS32 (clk1, clk2);

input clk1, clk2;                  // Two-phase clock

reg [31:0] PC, IF_ID_IR, IF_ID_NPC;
reg [31:0] ID_EX_IR, ID_EX_NPC, ID_EX_A, ID_EX_B, ID_EX_Imm;
reg [2:0]  ID_EX_type, EX_MEM_type, MEM_WB_type; // type is a parameter RR_ALU = 3'b000, RM_ALU = 3'b001, Load = 3'b010, Store = 3'b011, Branch = 3'b100, Halt = 3'b101;
reg [31:0] EX_MEM_IR, EX_MEM_ALUOut, EX_MEM_B;
reg        EX_MEM_cond;
reg [31:0] MEM_WB_IR, MEM_WB_ALUOut, MEM_WB_LMD;

reg [31:0] Reg [0:31];             // Register bank (32 x 32)
reg [31:0] Mem [0:1023];           // 1024 x 32 memory

parameter ADD=6'b000000, SUB=6'b000001, AND=6'b000010, OR=6'b000011,
          SLT=6'b000100, MUL=6'b000101, HLT=6'b111111, LW=6'b001000,
          SW=6'b001001, ADDI=6'b001010, SUBI=6'b001011, SLTI=6'b001100,
          BNEQZ=6'b001101, BEQZ=6'b001110;

always @ (posedge clk1)        // IF Stage
if (HALTED == 0)
begin
    if (((EX_MEM_IR[31:26] == BEQZ) && (EX_MEM_cond == 1)) ||
        ((EX_MEM_IR[31:26] == BNEQZ) && (EX_MEM_cond == 0)))
    begin
        IF_ID_IR      <= #2 MEM[EX_MEM_ALUOut];
        TAKEN_BRANCH  <= #2 1'b1;
        IF_ID_NPC     <= #2 EX_MEM_ALUOut + 1;
        PC            <= #2 EX_MEM_ALUOut + 1;
    end
    else
    begin
        IF_ID_IR      <= #2 MEM[PC];
        IF_ID_NPC     <= #2 PC + 1;
        PC            <= #2 PC + 1;
    end
end

always @(posedge clk2)          // ID Stage
if (HALTED == 0)
begin
    if (IF_ID_IR[25:21] == 5'b00000)  
        ID_EX_A <= 0;
    else 
        ID_EX_A <= #2 Reg[IF_ID_IR[25:21]];  // "rs"

    if (IF_ID_IR[20:16] == 5'b00000)  
        ID_EX_B <= 0;
    else 
        ID_EX_B <= #2 Reg[IF_ID_IR[20:16]];  // "rt"

    ID_EX_NPC <= #2 IF_ID_NPC;
    ID_EX_IR  <= #2 IF_ID_IR;
    ID_EX_Imm <= #2 {{16{IF_ID_IR[15]}}, {IF_ID_IR[15:0]}};
end

case (IF_ID_IR[31:26])
    ADD, SUB, AND, OR, SLT, MUL:  ID_EX_type <= #2 RR_ALU;
    ADDI, SUBI, SLTI:             ID_EX_type <= #2 RM_ALU;
    LW:                           ID_EX_type <= #2 LOAD;
    SW:                           ID_EX_type <= #2 STORE;
    BNEQZ, BEQZ:                  ID_EX_type <= #2 BRANCH;
    HLT:                          ID_EX_type <= #2 HALT;
    default:                      ID_EX_type <= #2 HALT;   // Invalid opcode
endcase
end

always @(posedge clk1)        // EX Stage
if (HALTED == 0)
begin
    EX_MEM_type   <= #2 ID_EX_type;
    EX_MEM_IR     <= #2 ID_EX_IR;
    TAKEN_BRANCH  <= #2 0;

    case (ID_EX_type)
        RR_ALU: begin
            case (ID_EX_IR[31:26])    // "opcode"
                ADD:    EX_MEM_ALUOut <= #2 ID_EX_A + ID_EX_B;
                SUB:    EX_MEM_ALUOut <= #2 ID_EX_A - ID_EX_B;
                AND:    EX_MEM_ALUOut <= #2 ID_EX_A & ID_EX_B;
                OR:     EX_MEM_ALUOut <= #2 ID_EX_A | ID_EX_B;
                SLT:    EX_MEM_ALUOut <= #2 ID_EX_A < ID_EX_B;
                default: EX_MEM_ALUOut <= #2 32'hxxxxxxxx;
            endcase
        end
    endcase
end

RM_ALU: begin
    case (ID_EX_IR[31:26])    // "opcode"
        ADDI:   EX_MEM_ALUOut <= #2 ID_EX_A + ID_EX_Imm;
        SUBI:   EX_MEM_ALUOut <= #2 ID_EX_A - ID_EX_Imm;
        SLTI:   EX_MEM_ALUOut <= #2 ID_EX_A < ID_EX_Imm;
        default: EX_MEM_ALUOut <= #2 32'hxxxxxxxx;
    endcase
end

LOAD, STORE: begin
    EX_MEM_ALUOut <= #2 ID_EX_A + ID_EX_Imm;
    EX_MEM_B      <= #2 ID_EX_B;
end

BRANCH: begin
    EX_MEM_ALUOut <= #2 ID_EX_NPC + ID_EX_Imm;
    EX_MEM_cond   <= #2 (ID_EX_A == 0);
end

always @(posedge clk2)        // MEM stage
if (HALTED == 0)
begin
    MEM_WB_type <= #2 EX_MEM_type;
    MEM_WB_IR   <= #2 EX_MEM_IR;

    case (EX_MEM_type)
        RR_ALU, RM_ALU:
            MEM_WB_ALUOut <= #2 EX_MEM_ALUOut;
        LOAD:
            MEM_WB_LMD <= #2 Mem[EX_MEM_ALUOut];
        STORE: if (TAKEN_BRANCH == 0)   // Disable Write
            Mem[EX_MEM_ALUOut] <= #2 EX_MEM_B;
    endcase
end

always @(posedge clk1)        // WB Stage
begin
    if (TAKEN_BRANCH == 0)    // Disable write if branch taken
    case (MEM_WB_type)
        RR_ALU:  Reg[MEM_WB_IR[15:11]] <= #2 MEM_WB_ALUOut;   // "rd"
        RM_ALU:  Reg[MEM_WB_IR[20:16]] <= #2 MEM_WB_ALUOut;   // "rt"
        LOAD:    Reg[MEM_WB_IR[20:16]] <= #2 MEM_WB_LMD;      // "rt"
        HALT:    HALTED <= #2 1'b1;
    endcase
end
endmodule

Example 1
- Add three numbers 10, 20 and 30 stored in processor registers.
- The steps:
    • Initialize register R1 with 10.
    • Initialize register R2 with 20.
    • Initialize register R3 with 25.
    • Add the three numbers and store the sum in R4, R5. R4 = R1 + R2 , R5 = R1 + R2 + R3


Assembly Language Program     | Machine Code (in Binary)
---------------------------------------------------------------
ADDI R1, R0, 10               | 001010 00000 00001 00000000001010
ADDI R2, R0, 20               | 001010 00000 00010 00000000010100
ADDI R3, R0, 25               | 001010 00000 00011 00000000011001
ADD  R4, R1, R2               | 000000 00001 00010 00100 00000 00000
ADD  R5, R4, R3               | 000000 00100 00011 00101 00000 00000
HLT                           | 111111 00000 00000 00000 00000 00000


Instruction        | Cycle 1 | Cycle 2 | Cycle 3 | Cycle 4 | Cycle 5
--------------------------------------------------------------------
ADD R1, R2, R3     |   IF    |   ID    |   EX    |   MEM   |   WB
ADD R5, R1, R8     |         |   IF    |   ID    |   EX    |   MEM

Cycle 1 : clk1
Cycle 2 : clk2
Cycle 3 : clk1
Cycle 4 : clk2
Cycle 5 : clk1

// TEST BENCH FOR EXAMPLE 1
module test_mips32;

reg clk1, clk2;
integer k;

pipe_MIPS32 mips (clk1, clk2);

initial
begin
    clk1 = 0; clk2 = 0;        // Generating two-phase clock
    repeat (20)
    begin
        #5 clk1 = 1; #5 clk1 = 0;
        #5 clk2 = 1; #5 clk2 = 0;
    end
end
initial
begin
    for (k = 0; k < 31; k = k + 1)
        mips.Reg[k] = k;

    mips.Mem[0] = 32'h2801000a;   // ADDI  R1, R0, 10
    mips.Mem[1] = 32'h28020014;   // ADDI  R2, R0, 20
    mips.Mem[2] = 32'h28030019;   // ADDI  R3, R0, 25
    mips.Mem[3] = 32'h0ce77800;   // OR    R7, R7, R7  -- dummy instr.
    mips.Mem[4] = 32'h0ce77800;   // OR    R7, R7, R7  -- dummy instr.
    mips.Mem[5] = 32'h00222000;   // ADD   R4, R1, R2
    mips.Mem[6] = 32'h0ce77800;   // OR    R7, R7, R7  -- dummy instr.
    mips.Mem[7] = 32'h00832000;   // ADD   R5, R4, R3
    mips.Mem[8] = 32'hfc000000;   // HLT
end
mips.HALTED = 0;
mips.PC = 0;
mips.TAKEN_BRANCH = 0;

#280
for (k = 0; k < 6; k = k + 1)
    $display ("R%1d = %2d", k, mips.Reg[k]);
end

initial
begin
    $dumpfile ("mips.vcd");
    $dumpvars (0, test_mips32);
    #300 $finish;
end
endmodule
//R0 = 0
//R1 = 10
//R2 = 20
//R3 = 25
//R4 = 30
//R5 = 55


Example 2

Load a word stored in memory location 120, add 45 to it, and store the result in memory location 121.

The steps:
• Initialize register R1 with the memory address 120.
• Load the contents of memory location 120 into register R2.
• Add 45 to register R2.
• Store the result in memory location 121.

Assembly Language Program     | Machine Code (in Binary)
---------------------------------------------------------------
ADDI R1, R0, 120              | 001010 00000 00001 0000001111000
LW   R2, 0(R1)                | 001000 00001 00010 0000000000000
ADDI R2, R2, 45               | 001010 00010 00010 0000000101101
SW   R2, 1(R1)                | 001001 00001 00010 0000000000001
HLT                           | 111111 00000 00000 0000000000000

// TEST BENCH FOR EXAMPLE 2
module test_mips32;

reg clk1, clk2;
integer k;

pipe_MIPS32 mips (clk1, clk2);

initial
begin
    clk1 = 0; clk2 = 0;        // Generating two-phase clock
    repeat (20)
    begin
        #5 clk1 = 1; #5 clk1 = 0;
        #5 clk2 = 1; #5 clk2 = 0;
    end
end

initial
begin
    for (k = 0; k < 31; k = k + 1)
        mips.Reg[k] = k;

    mips.Mem[0] = 32'h28010078;   // ADDI  R1, R0, 120
    mips.Mem[1] = 32'h0c631800;   // OR    R3, R3, R3  -- dummy instr.
    mips.Mem[2] = 32'h20220000;   // LW    R2, 0(R1)
    mips.Mem[3] = 32'h0c631800;   // OR    R3, R3, R3  -- dummy instr.
    mips.Mem[4] = 32'h2842002d;   // ADDI  R2, R2, 45
    mips.Mem[5] = 32'h0c631800;   // OR    R3, R3, R3  -- dummy instr.
    mips.Mem[6] = 32'h24220001;   // SW    R2, 1(R1)
    mips.Mem[7] = 32'hfc000000;   // HLT

    mips.Mem[120] = 85;           // Initial data at memory[120]
end

mips.PC = 0;
mips.HALTED = 0;
mips.TAKEN_BRANCH = 0;

#500 $display ("Mem[120]: %4d \nMem[121]: %4d",
               mips.Mem[120], mips.Mem[121]);
end

initial
begin
    $dumpfile ("mips.vcd");
    $dumpvars (0, test_mips32);
    #600 $finish;
end

endmodule

// Mem[120]: 85
// Mem[121]: 130

Example 3

Compute the factorial of a number N stored in memory location 200. 
The result will be stored in memory location 198.

The steps:
• Initialize register R10 with the memory address 200.
• Load the contents of memory location 200 into register R3.
• Initialize register R2 with the value 1.
• In a loop, multiply R2 and R3, and store the product in R2.
• Decrement R3 by 1; if not zero, repeat the loop.
• Store the result (from R2) in memory location 198.


Assembly Language Program     | Machine Code (in Binary)
---------------------------------------------------------------
ADDI R10, R0, 200             | 001010 00000 01010 0000000011001000
ADDI R2, R0, 1                | 001010 00000 00010 0000000000000001
LW   R3, 0(R10)               | 001011 01010 00011 0000000000000000
Loop: MUL R2, R2, R3          | 001001 00010 00010 00011 0000000000
SUBI R3, R3, 1                | 001011 00011 00011 0000000000000001
BNEQZ R3, Loop                | 001100 00011 1111111111111111
SW   R2, -2(R10)              | 001010 01010 00010 1111111111111110
HLT                           | 111111 00000 00000 0000000000000000

// TEST BENCH FOR EXAMPLE 3
module test_mips32;

reg clk1, clk2;
integer k;

pipe_MIPS32 mips (clk1, clk2);

initial
begin
    clk1 = 0; clk2 = 0;        // Generating two-phase clock
    repeat (20)
    begin
        #5 clk1 = 1; #5 clk1 = 0;
        #5 clk2 = 1; #5 clk2 = 0;
    end
end

initial
begin
    for (k = 0; k < 31; k = k + 1)
        mips.Reg[k] = k;

    mips.Mem[0]  = 32'h280a00c8;   // ADDI  R10, R0, 200
    mips.Mem[1]  = 32'h28020001;   // ADDI  R2, R0, 1
    mips.Mem[2]  = 32'h0e094000;   // OR    R20, R20, R20 -- dummy instr.
    mips.Mem[3]  = 32'h21430000;   // LW    R3, 0(R10)
    mips.Mem[4]  = 32'h0e094000;   // OR    R20, R20, R20 -- dummy instr.
    mips.Mem[5]  = 32'h00621802;   // Loop: MUL  R2, R2, R3
    mips.Mem[6]  = 32'h00632022;   // SUBI  R3, R3, 1
    mips.Mem[7]  = 32'h0e094000;   // OR    R20, R20, R20 -- dummy instr.
    mips.Mem[8]  = 32'h1480fffc;   // BNEQZ R3, Loop (offset -4)
    mips.Mem[9]  = 32'h00000000;   // SW    R2, -2(R10)
    mips.Mem[10] = 32'hfc000000;   // HLT
end

mips.Mem[200] = 7;    // Find factorial of 7

mips.PC = 0;
mips.HALTED = 0;
mips.TAKEN_BRANCH = 0;

#2000 $display ("Mem[200] = %2d, Mem[198] = %6d",
                mips.Mem[200], mips.Mem[198]);
end

initial
begin
    $dumpfile ("mips.vcd");
    $dumpvars (0, test_mips32);
    $monitor ("R2: %4d", mips.Reg[2]);
    #3000 $finish;
end
endmodule

// Simulation Output Trace for Factorial of 7

R2: 2       // First multiplication step (initial multiply result)
R2: 1       // Reset/initialization check before loop stabilizes
R2: 7       // Loaded value from Mem[200] into R3, starting factorial loop
R2: 42      // 7 * 6 = 42
R2: 210     // 42 * 5 = 210
R2: 840     // 210 * 4 = 840
R2: 2520    // 840 * 3 = 2520
R2: 5040    // 2520 * 2 = 5040
R2: 5040    // Final result remains stable after loop ends
Mem[200] = 7, Mem[198] = 5040   // Input N=7, Output factorial=5040 stored in memory
