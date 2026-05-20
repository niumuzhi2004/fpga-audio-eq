`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/23/2017 10:07:26 AM
// Design Name: 
// Module Name: Axi4LiteManager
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
//////////////////////////////////////////////////////////////////////////////////
// Simple interface to AXI4LITE Manager
// Write: wrData, wrAddr valid on wr, wrDone asserted when write completed
// Read: rdAddr valid on rd, rdData valid on rdDone
// Assumptions
// Write:
//      Manager asserts both AWVALID, WVALID at the same time (i.e., doesn't wait for AWREADY before asserting WVALID). 
//          Valid because the MicroBlaze does it this way even if some Axi4Lite Managers don't
//      Manager waits 3 clock cycles after WREADY before asserting BREADY (this makes our Manager look like the Microblaze manager)
//      Manager always sets WSTRB to 'b1111 and supporter assumes 32 bit writes
//      Supporter asserts AWREADY, WREADY at the same time (makes sense and simplifies Supporter and Manager FSM)
//          We control the Supporter and this is easy
//      Supporter outputs BRESP = 0 and Manager ignores it (assumes no errors)
// Read:
//      Supporter always asserts ARREADY before or at the same time as RVALID (don't have to consider case where RVALID is asserted before ARREADY)
//          We control the Supporter and this is easy, Microblaze does it this way
//      Supporter outputs RRESP = 0 and Manager ignores it (assumes no errors)
module Axi4LiteManager # 
    (parameter C_M_AXI_ADDR_WIDTH = 8, C_M_AXI_DATA_WIDTH = 32)
    (
        // Simple Bus
        input  logic    [C_M_AXI_ADDR_WIDTH-1:0] wrAddr,
        input  logic    [C_M_AXI_DATA_WIDTH-1:0] wrData,
        input  logic    wr,
        output  logic   wrDone,
        input  logic    [C_M_AXI_ADDR_WIDTH-1:0] rdAddr,
        output logic    [C_M_AXI_DATA_WIDTH-1:0] rdData,
        input  logic    rd,
        output  logic   rdDone,
        // Axi4Lite Bus
        input  logic    M_AXI_ACLK,
        input  logic    M_AXI_ARESETN,
        output logic    [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_AWADDR,
        output logic    M_AXI_AWVALID,
        input  logic    M_AXI_AWREADY,
        output logic    [C_M_AXI_DATA_WIDTH-1:0] M_AXI_WDATA,
        output logic    [3:0] M_AXI_WSTRB,
        output logic    M_AXI_WVALID,
        input  logic    M_AXI_WREADY,
        output logic    [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_ARADDR,
        output logic    M_AXI_ARVALID,
        input  logic    M_AXI_ARREADY,
        input  logic    [C_M_AXI_DATA_WIDTH-1:0] M_AXI_RDATA,
        input  logic    [1:0] M_AXI_RRESP,
        input  logic    M_AXI_RVALID,
        output logic    M_AXI_RREADY,
        input  logic    [1:0] M_AXI_BRESP,
        input  logic    M_AXI_BVALID,
        output logic    M_AXI_BREADY
    );

// FSM States
typedef enum logic [3:0] {IDLE, WR1, WR2, WR3, WR4, RD1, RD2} statetype;
statetype nextState, currState;
// Write flops
logic [C_M_AXI_ADDR_WIDTH-1:0] wrAddrD, wrAddrQ ;
logic [C_M_AXI_DATA_WIDTH-1:0] wrDataD, wrDataQ ;
// Read flops
logic [C_M_AXI_ADDR_WIDTH-1:0] rdAddrD, rdAddrQ ;

// Combinational Logic
always_comb begin
    nextState = currState ;
    M_AXI_AWADDR = 0 ;
    M_AXI_AWVALID = 0 ;
    M_AXI_WDATA = 0 ;
    M_AXI_WSTRB = 15 ;
    M_AXI_WVALID = 0 ;
    M_AXI_ARADDR = 0 ;
    M_AXI_ARVALID = 0 ;
    M_AXI_RREADY = 0 ;
    M_AXI_BREADY = 0 ;
    // Write signal
    wrDone = 0 ;
    wrDataD = wrDataQ ;
    wrAddrD = wrAddrQ ;
    // Read signals
    rdDone = 0 ;
    rdData = 0 ;
    rdAddrD = rdAddrQ ;
    
    case (currState)
        IDLE: begin
            if ( wr ) begin
                wrDataD = wrData ;
                wrAddrD = wrAddr ;
                nextState = WR1 ;
            end else if ( rd ) begin
                rdAddrD = rdAddr ;
                nextState = RD1 ;
            end
        end
        WR1: begin
            M_AXI_AWADDR = wrAddrQ ;
            M_AXI_AWVALID = 1 ;
            M_AXI_WDATA = wrDataQ ;
            M_AXI_WVALID = 1 ;
            if ( M_AXI_AWREADY && M_AXI_WREADY ) begin
                nextState = WR2 ;
            end
        end
        WR2: begin
            nextState = WR3 ;
        end
        WR3: begin
            nextState = WR4 ;
        end
        WR4: begin
            if ( M_AXI_BVALID ) begin 
               // All 3 acks in
                M_AXI_BREADY = 1 ;
                wrDone = 1 ;
                nextState = IDLE ;
            end
        end
        RD1: begin
            M_AXI_ARADDR = rdAddrQ ;
            M_AXI_ARVALID = 1 ;
            if ( M_AXI_ARREADY && M_AXI_RVALID ) begin
                M_AXI_RREADY = 1 ;
                rdData = M_AXI_RDATA ;
                rdDone = 1 ;
                nextState = IDLE ;
            end else if ( M_AXI_ARREADY ) begin
                nextState = RD2 ;
            end
        end
        RD2: begin
            // AR acknowledged but no RVALID yet
            M_AXI_ARVALID = 0 ; // Default but just to be clear
            M_AXI_ARADDR = rdAddrQ ;
            if ( M_AXI_RVALID ) begin
                M_AXI_RREADY = 1 ;
                rdData = M_AXI_RDATA ;
                rdDone = 1 ;
                nextState = IDLE ;
            end
        end            
        default: begin
            nextState = IDLE ;
        end
    endcase
end
// Sequential Logic
always_ff @ (posedge M_AXI_ACLK) begin
    if ( !M_AXI_ARESETN ) begin
        currState <= IDLE ;
        wrAddrQ <= 0 ;
        wrDataQ <= 0 ;
        rdAddrQ <= 0 ;
    end else begin
        currState <= nextState ;
        wrAddrQ <= wrAddrD ;
        wrDataQ <= wrDataD ;
        rdAddrQ <= rdAddrD ;
    end
end

endmodule
