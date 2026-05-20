`timescale 1ns / 1ps

module Axi4LiteEQ #
     (parameter C_S_AXI_ADDR_WIDTH = 6, C_S_AXI_DATA_WIDTH = 32, H_LENGTH = 279, BAND_NUM = 13, RAM_WIDTH = 16, RAM_ADDR_WIDTH = 9)
    (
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
        
    
    ////////////////////////////////////////////////
    // HRAM instantiation
    ////////////////////////////////////////////////
    logic [RAM_ADDR_WIDTH-1:0]          h_addr_D, h_addr_Q;
    
    logic signed [15:0] coeff[0:12];
    logic [8:0]  coeffAddr;
    logic [12:0] coeffWr;
    genvar j;
    
    generate
        for (j=0; j<13; j++) begin
            RAM #(
                .RAM_WIDTH(RAM_WIDTH),
                .RAM_ADDR_BITS(RAM_ADDR_WIDTH)
            ) HRAM (
                .clk(S_AXI_ACLK),
                .write_enable(coeffWr[j]),
                .output_data(coeff[j]),
                .address(coeffAddr),
                .input_data(wrData[RAM_WIDTH-1:0])
            );
        end
    endgenerate

    
    ////////////////////////////////////////////////
    // XRAM instantiation
    ////////////////////////////////////////////////
    logic [RAM_ADDR_WIDTH-1:0] x_addr_D, x_addr_Q;
    logic signed [15:0] x_output_data[1:0];
    logic [15:0] x_input_data; // this signal will be the lower 16 bits of wrData OR 0
    logic [RAM_ADDR_WIDTH-1:0] xAddr;
    logic [1:0] xBufferWr;

    generate
        for (j=0; j<2; j++) begin
            RAM #(
                .RAM_WIDTH(RAM_WIDTH),
                .RAM_ADDR_BITS(RAM_ADDR_WIDTH)
            ) XRAM (
                .clk(S_AXI_ACLK),                
                .write_enable(xBufferWr[j]),     
                .output_data(x_output_data[j]),       
                .address(xAddr),               
                .input_data(x_input_data)  // this signal will be the lower 16 bits of wrData OR 0   
            );    
        end
    endgenerate
    
    // states definition      
    typedef enum logic [3:0] {IDLE, WR1, WR2, WR3, WR4, INIT1} statetype;    
    statetype nextState, currState;
    
    localparam C_S_AXI_DATA_WIDTH_HALF = C_S_AXI_DATA_WIDTH / 2; // 16
    
    // flip-flops for attenuation coefficients
    integer i, k, m, p;
    logic signed [15:0] attenD [BAND_NUM-1:0], attenQ [BAND_NUM-1:0];
    
    always_comb begin
        for (i=0; i<BAND_NUM; i++) begin
            attenD[i] = attenQ[i];
            if(wrAddr == 4*(i+2) && wr) begin
                attenD[i] = wrData;
            end
        end
    end
    
    always_ff @(posedge S_AXI_ACLK) begin
        for (k=0; k<BAND_NUM; k++) begin
            if (!S_AXI_ARESETN) begin
                attenQ[k] <= 0;
            end else begin
                attenQ[k] <= attenD[k];
            end
        end
    end
    
    
    // flip flops for calculation
    logic signed [RAM_WIDTH*2-1:0]      acc_D [BAND_NUM-1:0], acc_Q [BAND_NUM-1:0];
    logic signed [15:0]                 output_D, output_Q;
    logic signed [31:0]                 intermediate;
    logic [3:0]                         bandCounter_D, bandCounter_Q;
    logic                               channel_D, channel_Q;

    // Sequential Logic
     always_ff @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            currState <= IDLE;
            x_addr_Q <= 0;
            h_addr_Q <= 0;
            for (p=0; p<BAND_NUM; p++) begin
                acc_Q[p] <= 0;
            end
            output_Q <= 0;
            bandCounter_Q <= 0;
            channel_Q <= 0;
            
        end else begin
            currState <= nextState;
            x_addr_Q <= x_addr_D;
            h_addr_Q <= h_addr_D;
            acc_Q <= acc_D;
            output_Q <= output_D;
            bandCounter_Q <= bandCounter_D;
            channel_Q <= channel_D;
        end
    end
    
    
    // combinational logic
    always_comb begin
        nextState = currState;
        x_addr_D = x_addr_Q;
        h_addr_D = h_addr_Q;
        acc_D = acc_Q;
        output_D = output_Q;
        bandCounter_D = bandCounter_Q;
        channel_D = channel_Q;
        
        xAddr = x_addr_Q;  // mux output
        coeffAddr = h_addr_Q;
        x_input_data = wrData[15:0] ; // mux
        rdData = 0 ;
        coeffWr = 0;
        xBufferWr = 0;
        
        case(currState)
        
            IDLE: begin
                rdData[15:0] = output_Q;
                if (wrAddr == 0 && wr == 1) begin
                    h_addr_D = h_addr_Q + 1;
                    x_input_data = 'h0000;  
                    coeffWr[bandCounter_Q] = wr;
                    nextState = INIT1;
                end
                if (wrAddr == 4 && wr == 1) begin
                    output_D = 0;
                    xBufferWr[channel_Q] = 1;                 
                    nextState = WR1;
                end
            end
            
            INIT1: begin
                coeffWr[bandCounter_Q] = wr;
                xAddr = h_addr_Q ;      
                x_input_data = 'h0000;
                xBufferWr[0] = wr;
                xBufferWr[1] = wr;
                
                if (h_addr_Q < H_LENGTH && wr) begin
                    h_addr_D = h_addr_Q + 1;
                    nextState = INIT1;
                end else begin
                    if  (h_addr_Q == H_LENGTH && bandCounter_Q < BAND_NUM) begin
                        x_addr_D = 0;
                        h_addr_D = 0;
                        bandCounter_D = bandCounter_Q + 1;
                        nextState = INIT1;
                    end else if (bandCounter_Q == BAND_NUM) begin
                        x_addr_D = 0;
                        bandCounter_D = 0;
                        xBufferWr[0] = 0;
                        xBufferWr[1] = 0;
                        nextState = IDLE;
                    end
                    if (wr) begin
                        h_addr_D = 0;        
                    end
                end
            end
                
            WR1: begin        
               h_addr_D = 0;      
               for (m=0; m<BAND_NUM; m++) begin          
                  acc_D[m] = 0;
               end
               xBufferWr[channel_Q] = 0;    
               nextState = WR2;
               if (x_addr_Q == 511) begin
                    x_addr_D = H_LENGTH - 1;
               end
            end
            
            WR2: begin      
               if (h_addr_Q == H_LENGTH) begin
                    for (m=0; m<BAND_NUM; m++) begin
                        acc_D[m] = acc_Q[m] + (32'd1 << 14);
                    end
                   nextState = WR3;
               end else begin
                    for (m=0; m<BAND_NUM; m++) begin
                        acc_D[m] = acc_Q[m] + x_output_data[channel_Q] * coeff[m];
                    end
                   h_addr_D = h_addr_Q + 1;
                   if ( h_addr_Q <= H_LENGTH - 2 ) begin
                       if (x_addr_Q == 0) begin
                            x_addr_D = H_LENGTH - 1;
                       end
                       else begin
                            x_addr_D = x_addr_Q - 1;
                       end
                   end
                   nextState = WR2;
               end             
            end
            
            WR3: begin
                output_D = 0;
                for (m=0; m<BAND_NUM; m++) begin
//                    intermediate = ($signed(acc_Q[m][30:15]) * attenQ[m]) + (32'd1 << 13);
                    intermediate = ($signed(acc_Q[m][30:15]) * attenQ[m]);
                    output_D = output_D + $signed(intermediate[29:14]);
                end
                if (!channel_Q) begin
                    x_addr_D = x_addr_Q - 1;
                end
                nextState = WR4;
            end
            
            WR4: begin
               if (x_addr_Q == 511) begin
                    x_addr_D = H_LENGTH - 1;
               end
               
               rdData[15:0] = output_Q;
               rdData[16] = 1'b1;
               if (rd == 1'b1) begin
                   channel_D = !channel_Q;
                   nextState = IDLE;
               end
            end
            
            default: begin
                nextState = IDLE;
            end  
        endcase
    end
endmodule