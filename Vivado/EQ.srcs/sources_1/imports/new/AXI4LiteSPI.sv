`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/23/2025 01:45:04 PM
// Design Name: 
// Module Name: ADC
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


module AXI4LiteSPI #(parameter C_S_AXI_ADDR_WIDTH = 6, C_S_AXI_DATA_WIDTH = 32, BITS = 6)(
    // SPI signals
    input  logic SDO,
    output logic SDI,
    output logic CONV,
    output logic SCK,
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
    
    ////////////////////////////////////////////////////////////////
    // Axi4Lite Supporter instantiation
    ////////////////////////////////////////////////////////////////
    logic   [C_S_AXI_ADDR_WIDTH-1:0] wrAddr ;
    logic   [C_S_AXI_DATA_WIDTH-1:0] wrData ;
    logic   wr ;
    logic   [C_S_AXI_ADDR_WIDTH-1:0] rdAddr ;
    logic   [C_S_AXI_DATA_WIDTH-1:0] rdData ;
    logic   rd ;
    
    Axi4LiteSupporter #(.C_S_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH),.C_S_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH)) Axi4LiteSupporter1 (
        // Simple Bus
        .wrAddr(wrAddr),                    // output   [C_S_AXI_ADDR_WIDTH-1:0]
        .wrData(wrData),                    // output   [C_S_AXI_DATA_WIDTH-1:0]
        .wr(wr),                            // output
        .rdAddr(rdAddr),                    // output   [C_S_AXI_ADDR_WIDTH-1:0]
        .rdData(rdData),                    // input    [C_S_AXI_ADDR_WIDTH-1:0]
        .rd(rd),                            // output   
        // Axi4Lite Bus
        .S_AXI_ACLK(S_AXI_ACLK),            // input
        .S_AXI_ARESETN(S_AXI_ARESETN),      // input
        .S_AXI_AWADDR(S_AXI_AWADDR),        // input    [C_S_AXI_ADDR_WIDTH-1:0]
        .S_AXI_AWVALID(S_AXI_AWVALID),      // input
        .S_AXI_AWREADY(S_AXI_AWREADY),      // output
        .S_AXI_WDATA(S_AXI_WDATA),          // input    [C_S_AXI_DATA_WIDTH-1:0]
        .S_AXI_WSTRB(S_AXI_WSTRB),          // input    [3:0]
        .S_AXI_WVALID(S_AXI_WVALID),        // input
        .S_AXI_WREADY(S_AXI_WREADY),        // output        
        .S_AXI_ARADDR(S_AXI_ARADDR),        // input    [C_S_AXI_ADDR_WIDTH-1:0]
        .S_AXI_ARVALID(S_AXI_ARVALID),      // input
        .S_AXI_ARREADY(S_AXI_ARREADY),      // output
        .S_AXI_RDATA(S_AXI_RDATA),          // output   [C_S_AXI_DATA_WIDTH-1:0]
        .S_AXI_RRESP(S_AXI_RRESP),          // output   [1:0]
        .S_AXI_RVALID(S_AXI_RVALID),        // output    
        .S_AXI_RREADY(S_AXI_RREADY),        // input
        .S_AXI_BRESP(S_AXI_BRESP),          // output   [1:0]
        .S_AXI_BVALID(S_AXI_BVALID),        // output
        .S_AXI_BREADY(S_AXI_BREADY)         // input
        ) ;
    
    logic [BITS:0] totalBitsD, totalBits;
    logic [2**(BITS-1)-1:0] totalCyclesD, totalCycles, regSDOD, regSDO, regSDID, regSDI, numOfBitsD, numOfBits, numOfCyclesD, numOfCycles;
    logic rdy, rdyD, readyToStart, readyToStartD;
    
    typedef enum logic [9:0] {IDLE, START, WAIT1, WAIT2, WAIT3, FIRST, SECOND, THIRD, FOURTH, CHILL} statetype;
    statetype nextState, currState;
    
    //Sequential Logic 
    always_ff @ (posedge(S_AXI_ACLK)) begin
        if (!S_AXI_ARESETN) begin
            currState   <= IDLE       ;
            totalBits   <= 0          ;
            totalCycles <= 0          ;
            regSDO      <= 0          ;
            regSDI      <= 0          ;
            rdy         <= 0          ;
            numOfBits   <= 0          ;
            numOfCycles <= 0          ;
            readyToStart<= 0          ;
            
        end else begin
            currState   <= nextState   ;
            totalBits   <= totalBitsD  ;
            totalCycles <= totalCyclesD;
            regSDO      <= regSDOD     ;
            regSDI      <= regSDID     ;
            rdy         <= rdyD        ;
            numOfBits   <= numOfBitsD  ;
            numOfCycles <= numOfCyclesD;
            readyToStart<= readyToStartD;
            
        end     
    end
    
    
    
    always_comb begin 
        nextState    = currState  ;
        totalBitsD   = totalBits  ;
        totalCyclesD = totalCycles;
        regSDOD      = regSDO     ;
        regSDID      = regSDI     ;
        CONV         = 0          ;
        SDI          = 0          ;
        SCK          = 0          ;
        totalCyclesD = totalCycles - 1;
        rdData[16]   = rdy;
        rdData[15:0] = regSDO;
        rdData[31:17] = 0;
        rdyD         = rdy;
        readyToStartD= readyToStart;
        numOfBitsD   = numOfBits ;
        numOfCyclesD = numOfCycles;
        
        if (wr && wrAddr == 'h0) begin
            numOfCyclesD = wrData;
        end
        
        if (wr && wrAddr == 'h4) begin
            numOfBitsD = wrData;
            readyToStartD = 1;
        end
        
        if (wr && wrAddr == 'h8) begin
            regSDID   = wrData;
            
        end
        
        
        case(currState)
        
            IDLE: begin
                CONV = 1;
                if (rd) begin
                    rdyD = 0;
                end
                if(totalCycles != 0 && totalBits != 0) begin
                    nextState = START ;
                end
                else if (readyToStart) begin
                    totalCyclesD  = numOfCycles;
                    totalBitsD    = numOfBits  ;
                    readyToStartD = 0;
                end
                else if (totalCycles == 0 && totalBits == 0) begin
                    totalCyclesD  = numOfCycles;
                    totalBitsD    = numOfBits  ;
                end
            end
            
            START: begin
                nextState   = WAIT1          ;
            end
            
            WAIT1: begin
                SDI       = regSDI[totalBits-1];
                nextState = WAIT2              ;

            end
            
            WAIT2: begin
                SDI       = regSDI[totalBits-1];
                nextState = FIRST;
            end
            
            WAIT3: begin 
                SDI       = regSDI[totalBits-1];
                nextState = WAIT2;
            end
            
            FIRST: begin
                SDI       = regSDI[totalBits-1];
                SCK       = 1     ;
                nextState = SECOND;
            end
            
            SECOND: begin
                SDI       = regSDI[totalBits-1];
                SCK  = 1;
                nextState = THIRD;
            end
            
            THIRD: begin
                SCK  = 1;
                regSDOD[totalBits-1] = SDO;
                SDI = regSDI[totalBits-1];
                totalBitsD = totalBits-1;
                nextState = FOURTH;
            end
            
            FOURTH: begin
                if (totalBits != 0) begin
                    SDI = regSDI[totalBits-1];
                    nextState = WAIT3;
                end
                else begin
                    nextState = CHILL;
                end
            end
            
            CHILL: begin
                CONV = 1;
                if (rd) begin
                    rdyD = 1;
                    nextState = IDLE;
                end

            end
            
            default: begin
                nextState = currState;
            end
        endcase
        
        
    end
    
endmodule
