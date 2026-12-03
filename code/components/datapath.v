// datapath.v - 5-stage pipelined RISC-V datapath

module datapath (
    input         clk, reset,
    input  [1:0]  ForwardAE, ForwardBE,
    input         StallF, StallD, FlushD, FlushE,
    output [4:0]  Rs1D, Rs2D,
    output [4:0]  Rs1E, Rs2E, RdE,
    output [4:0]  RdM,
    output [4:0]  RdW,
    output        RegWriteM, RegWriteW,
    output        ResultSrcE0,
    output        PCSrcE,       
    output [31:0] Mem_WrAddr, Mem_WrData,
    output        MemWrite,
    output [ 2:0] funct3M,
    input  [31:0] ReadData,
    output [31:0] PC,
    input  [31:0] InstrF,
    output [31:0] Result,
    output [31:0] PCW, ALUResultW, WriteDataW
);

    // fetch
    wire [31:0] PCPlus4F, PCNextF, PCNextE;

    reset_ff #(32) pcreg (
        .clk   (clk), .rst (reset), .stall (StallF),
        .d     (PCNextF), .q (PC)
    );

    adder #(32) pcadd4 (
        .a   (PC), .b (32'd4), .sum (PCPlus4F)
    );

    assign PCNextF = PCSrcE ? PCNextE : PCPlus4F; 

      // if/id
    wire [31:0] InstrD, PCD;

    pl_reg_fd plfd (
        .clk      (clk), .stall (StallD), .flush (FlushD),
        .InstrF   (InstrF), .PCF (PC), 
        .InstrD   (InstrD), .PCD (PCD) 
    );

    // decode
    assign Rs1D = InstrD[19:15];
    assign Rs2D = InstrD[24:20];

    wire [4:0]  RdD     = InstrD[11:7];
    wire [2:0]  funct3D = InstrD[14:12];

    wire [31:0] RD1D, RD2D, ImmExtD;
    wire        RegWriteD, MemWriteD, ALUSrcD, JumpD, JalrD, BranchD, PC_SrcAD, IsLuiD;
    wire [1:0]  ResultSrcD;
    wire [2:0]  ImmSrcD;        
    wire [3:0]  ALUControlD;

    controller ctl (
        .op         (InstrD[6:0]), .funct3 (funct3D), .funct7b5 (InstrD[30]),
        .ResultSrc  (ResultSrcD), .MemWrite (MemWriteD), .Branch (BranchD),
        .ALUSrc     (ALUSrcD), .RegWrite (RegWriteD), .Jump (JumpD), .Jalr (JalrD),
        .ImmSrc     (ImmSrcD), .PC_SrcA (PC_SrcAD), .IsLui(IsLuiD), .ALUControl (ALUControlD) 
    );

    imm_extend ext (
        .instr (InstrD[31:7]), .immsrc (ImmSrcD), .immext (ImmExtD)
    );

    reg_file rf (
        .clk (clk), .wr_en (RegWriteW),
        .rd_addr1 (Rs1D), .rd_addr2 (Rs2D),
        .wr_addr (RdW), .wr_data (Result),
        .rd_data1 (RD1D), .rd_data2 (RD2D)
    );

    // ID/EX PIPELINE REGISTER
    wire [31:0] RD1E, RD2E, ImmExtE, PCE;
    wire [2:0]  funct3E;
    wire        RegWriteE, MemWriteE, JumpE, JalrE, BranchRawE, ALUSrcE, PC_SrcAE, IsLuiE;
    wire [1:0]  ResultSrcE;
    wire [3:0]  ALUControlE;

    pl_reg_de plde (
        .clk (clk), .stall (StallD), .flush (FlushE),
        .RD1D (RD1D), .RD2D (RD2D), .ImmExtD (ImmExtD), .PCD (PCD), 
        .Rs1D (Rs1D), .Rs2D (Rs2D), .RdD (RdD), .funct3D (funct3D),
        .IsLuiD (IsLuiD), 
        .RegWriteD (RegWriteD), .MemWriteD (MemWriteD), .JumpD (JumpD), .JalrD (JalrD), .BranchD (BranchD), 
        .ALUSrcD (ALUSrcD), .PC_SrcAD (PC_SrcAD),
        .ResultSrcD (ResultSrcD), .ALUControlD (ALUControlD),

        .RD1E (RD1E), .RD2E (RD2E), .ImmExtE (ImmExtE), .PCE (PCE), 
        .Rs1E (Rs1E), .Rs2E (Rs2E), .RdE (RdE), .funct3E (funct3E),
        .IsLuiE (IsLuiE), 
        .RegWriteE (RegWriteE), .MemWriteE (MemWriteE), .JumpE (JumpE), .JalrE (JalrE), .BranchE (BranchRawE), 
        .ALUSrcE (ALUSrcE), .PC_SrcAE (PC_SrcAE),
        .ResultSrcE (ResultSrcE), .ALUControlE (ALUControlE)
    );

    assign ResultSrcE0 = ResultSrcE[0];

    // execute
    wire [31:0] ALUResultM, WriteDataM, PCPlus4M; 
    wire        MemWriteM;
    wire [ 1:0] ResultSrcM;

    // Calculate PC+4 dynamically in Execute stage
    wire [31:0] PCPlus4E = PCE + 32'd4;

    // SrcA: RD1E, PCE (AUIPC), or 0 (LUI)
    wire [31:0] SrcA_muxed;
    reg  [31:0] SrcA; 

    mux2 #(32) srcamux (
        .d0  (RD1E),
        .d1  (PCE),
        .sel (PC_SrcAE),
        .y   (SrcA_muxed)
    );

    always @(*) begin
        case (ForwardAE)
            2'b10:   SrcA = ALUResultM;
            2'b01:   SrcA = Result;
            default: SrcA = SrcA_muxed;
        endcase
    end

    // LUI Bypass Mux 
    wire [31:0] SrcA_final = IsLuiE ? 32'b0 : SrcA;

    // SrcB: RD2E forwarded, then immediate mux
    wire [31:0] SrcB;
    reg  [31:0] SrcB_forwarded;      

    always @(*) begin
        case (ForwardBE)
            2'b10:   SrcB_forwarded = ALUResultM;
            2'b01:   SrcB_forwarded = Result;
            default: SrcB_forwarded = RD2E;
        endcase
    end

    mux2 #(32) srcbmux (
        .d0  (SrcB_forwarded),
        .d1  (ImmExtE),
        .sel (ALUSrcE),
        .y   (SrcB)
    );

    wire [31:0] StoreDataE = SrcB_forwarded;

    // ALU
    wire [31:0] ALUResultE;
    wire        ZeroE, SltE, LtuE;

    alu alu_inst (
        .a        (SrcA_final), 
        .b        (SrcB),
        .alu_ctrl (ALUControlE),
        .alu_out  (ALUResultE),
        .zero     (ZeroE),
        .alu_slt  (SltE),
        .ltu      (LtuE)
    );

    // branching
    wire BranchE;
    branching_unit bu (
        .funct3    (funct3E),
        .is_branch (BranchRawE),
        .Zero      (ZeroE),
        .Slt       (SltE),
        .Ltu       (LtuE),
        .Branch    (BranchE)
    );

    wire [31:0] PCTargetE;
    adder #(32) branch_adder (
        .a   (PCE),
        .b   (ImmExtE),
        .sum (PCTargetE)
    );

    assign PCSrcE = BranchE | JumpE | JalrE;

    mux2 #(32) pcnexte_mux (
        .d0  (PCTargetE),
        .d1  (ALUResultE),
        .sel (JalrE), 
        .y   (PCNextE)
    );

    // ex/mem
    pl_reg_em plem (
        .clk         (clk),
        .ALUResultE  (ALUResultE),
        .WriteDataE  (StoreDataE),   
        .PCPlus4E    (PCPlus4E), 
        .RdE         (RdE),
        .funct3E     (funct3E),  

        .RegWriteE   (RegWriteE),
        .MemWriteE   (MemWriteE),
        .ResultSrcE  (ResultSrcE),

        .ALUResultM  (ALUResultM),
        .WriteDataM  (WriteDataM),
        .PCPlus4M    (PCPlus4M),
        .RdM         (RdM),
        .funct3M     (funct3M),    

        .RegWriteM   (RegWriteM),
        .MemWriteM   (MemWriteM),
        .ResultSrcM  (ResultSrcM)
    );

    // memory interfacing
    assign Mem_WrAddr = ALUResultM;
    assign Mem_WrData = WriteDataM;
    assign MemWrite   = MemWriteM;

    // mem/wb
    wire [31:0] ALUResultW_int, ReadDataW, PCPlus4W;
    wire [1:0]  ResultSrcW;

    pl_reg_mw plmw (
        .clk         (clk),
        .ALUResultM  (ALUResultM),
        .ReadDataM   (ReadData),
        .WriteDataM  (WriteDataM),
        .PCPlus4M    (PCPlus4M),
        .RdM         (RdM),

        .RegWriteM   (RegWriteM),
        .ResultSrcM  (ResultSrcM),

        .ALUResultW  (ALUResultW_int),
        .ReadDataW   (ReadDataW),
        .WriteDataW  (WriteDataW),
        .PCPlus4W    (PCPlus4W),
        .RdW         (RdW),

        .RegWriteW   (RegWriteW),
        .ResultSrcW  (ResultSrcW)
    );

    // wb
    mux4 #(32) resultmux (
        .d0  (ALUResultW_int),
        .d1  (ReadDataW),
        .d2  (PCPlus4W),
        .d3  (32'b0), 
        .sel (ResultSrcW),
        .y   (Result)
    );

    assign PCW        = PCPlus4W - 32'd4;
    assign ALUResultW = ALUResultW_int;

endmodule