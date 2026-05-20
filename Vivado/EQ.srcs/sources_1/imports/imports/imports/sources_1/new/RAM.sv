`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/02/2025 09:23:46 AM
// Design Name: 
// Module Name: HRAM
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


module RAM # (parameter RAM_WIDTH = 32, RAM_ADDR_BITS = 6)(
   
    input logic clk,
    input logic write_enable,
    output logic [RAM_WIDTH-1:0] output_data,
    input logic [RAM_ADDR_BITS-1:0] address,
    input logic [RAM_WIDTH-1:0] input_data) ;
    
   (* ram_style="distributed" *)
   
   logic [RAM_WIDTH-1:0] RAM [(2**RAM_ADDR_BITS)-1:0];

   always @(posedge clk) begin
      if (write_enable) begin
         RAM[address] <= input_data;
     end
   end
   assign output_data = RAM[address];

    
endmodule
