`resetall
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06/11/2017 01:28:38 PM
// Design Name: 
// Module Name: Axi4-LiteSupporter
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
//
// Supporter for Axi4-Lite bus
//////////////////////////////////////////////////////////////////////////////////
// Create a simple bus from decoded Axi4Lite read/write bus cycles:
// Write: wrAddr, wrData valid on wr
// Read: rdData, rdAddr valid on rd
// Assumptions: See Axi4LiteManage comments

module Axi4LiteSupporter # 
    (parameter C_S_AXI_ADDR_WIDTH = 6, C_S_AXI_DATA_WIDTH = 32)
    (
        // Simple Bus
        output logic  [C_S_AXI_ADDR_WIDTH-1:0] wrAddr,
        output logic  [C_S_AXI_DATA_WIDTH-1:0] wrData,
        output logic  wr,
        output logic  [C_S_AXI_ADDR_WIDTH-1:0] rdAddr,
        input  logic  [C_S_AXI_DATA_WIDTH-1:0] rdData,
        output logic  rd,
        // Axi4Lite Bus
        input  logic  S_AXI_ACLK,
        input  logic  S_AXI_ARESETN,
        input  logic  [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR,
        input  logic  S_AXI_AWVALID,
        output logic  S_AXI_AWREADY,
        input  logic  [C_S_AXI_DATA_WIDTH-1:0] S_AXI_WDATA,
        input  logic  [3:0] S_AXI_WSTRB,
        input  logic  S_AXI_WVALID,
        output logic  S_AXI_WREADY,
        input  logic  [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR,
        input  logic  S_AXI_ARVALID,
        output logic  S_AXI_ARREADY,
        output logic  [C_S_AXI_DATA_WIDTH-1:0] S_AXI_RDATA,
        output logic  [1:0] S_AXI_RRESP,
        output logic  S_AXI_RVALID,
        input  logic  S_AXI_RREADY,
        output logic  [1:0] S_AXI_BRESP,
        output logic  S_AXI_BVALID,
        input  logic  S_AXI_BREADY
    );

// FSM States
typedef enum logic [3:0] {IDLE, WR1, RD1} statetype;
statetype nextState, currState;

// Read flop input for rdData
logic [C_S_AXI_DATA_WIDTH-1:0] rdDataD, rdDataQ ;


// Combinational Logic
always_comb begin
    nextState = currState ;
    S_AXI_AWREADY = 0 ;
    S_AXI_WREADY = 0 ;
    S_AXI_ARREADY = 0 ;
    S_AXI_RDATA = 0 ;
    S_AXI_RRESP = 0 ;
    S_AXI_RVALID = 0 ;
    S_AXI_BRESP = 0 ;
    S_AXI_BVALID = 0 ;
    // Write flops
    wrAddr = 0 ;
    wrData = 0 ;
    wr = 0 ;
    // Read flops
    rdDataD = rdDataQ ;
    rdAddr = 0 ;
    rd = 0 ;
    case (currState)
        IDLE: begin
            if ( S_AXI_AWVALID && S_AXI_WVALID ) begin
                nextState = WR1 ;
                S_AXI_WREADY = 1 ;
                S_AXI_AWREADY = 1 ;
                wrData = S_AXI_WDATA ;
                wrAddr = S_AXI_AWADDR ;
                wr = 1 ;
            end else if ( S_AXI_ARVALID ) begin
                nextState = RD1 ;
                rd = 1 ; 
                rdAddr = S_AXI_ARADDR ;
                rdDataD = rdData ;
                S_AXI_ARREADY = 1 ;
            end
        end
        WR1: begin
            S_AXI_BVALID = 1 ;
            S_AXI_BRESP = 0 ;
            if ( S_AXI_BREADY ) begin
                nextState = IDLE ;
            end
        end
        RD1: begin
            S_AXI_RVALID = 1 ;   
            S_AXI_RDATA = rdDataQ ;
            S_AXI_RRESP = 0 ;
            if ( S_AXI_RREADY ) begin
                nextState = IDLE ;
            end
        end
        default: begin
            nextState = IDLE ;
        end
    endcase
end
// Sequential Logic
always_ff @ (posedge S_AXI_ACLK) begin
    if ( !S_AXI_ARESETN ) begin
        currState <= IDLE ;
        rdDataQ <= 0 ;
    end else begin
        currState <= nextState ;
        rdDataQ <= rdDataD ;    
    end
end

endmodule
