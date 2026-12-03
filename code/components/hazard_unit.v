// hazard_unit.v - combinational hazard detection and resolution

module hazard_unit (
    input      [4:0] Rs1D, Rs2D,
    input      [4:0] Rs1E, Rs2E, RdE,
    input      [4:0] RdM, RdW,
    input            RegWriteM, RegWriteW,
    input            ResultSrcE0,   
    input            PCSrcE,        
    output reg [1:0] ForwardAE, ForwardBE,
    output           StallF, StallD,
    output           FlushD, FlushE
);
 
    wire lwStall = ResultSrcE0 & (RdE != 5'd0) & ((Rs1D == RdE) | (Rs2D == RdE));
	 
    always @(*) begin
        if      ((Rs1E == RdM) && RegWriteM && (Rs1E != 5'd0))
            ForwardAE = 2'b10;
        else if ((Rs1E == RdW) && RegWriteW && (Rs1E != 5'd0))
            ForwardAE = 2'b01;
        else
            ForwardAE = 2'b00;
    end

    always @(*) begin
        if      ((Rs2E == RdM) && RegWriteM && (Rs2E != 5'd0))
            ForwardBE = 2'b10;
        else if ((Rs2E == RdW) && RegWriteW && (Rs2E != 5'd0))
            ForwardBE = 2'b01;
        else
            ForwardBE = 2'b00;
    end
	 
    assign StallF = lwStall;
    assign StallD = lwStall;
    assign FlushD = PCSrcE;
    assign FlushE = lwStall | PCSrcE;

endmodule