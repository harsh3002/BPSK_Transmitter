`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.02.2026 08:56:13
// Design Name: 
// Module Name: Bit_Mapper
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


module Bit_Mapper#(
            parameter DATA_WIDTH = 16
)(
            //GLOBAL SIGNALS
            input                                clk_i,
            input                                rst_i,
            
            //INPUT SIGNALS
            input                                valid_i,
            input                                bit_data_i,
            
            //OUTPUT SIGNALS
            output logic signed [DATA_WIDTH-1:0] bit_data_o,
            output logic                         valid_o
    );
    
    //LOCALPARAM DECLARATION
    localparam HIGH_VAL =  32767;
    localparam LOW_VAL  = -32768;
    
    //LOGIC FOR BIT MAPPING
    always@(posedge clk_i)begin
        if(rst_i)begin
            bit_data_o  <= 0;
            valid_o     <= 0;
        end
        else begin
            if(valid_i)begin
                bit_data_o  <= bit_data_i ? HIGH_VAL : LOW_VAL;         // ASSIGN VALUES BASED ON INPUT BIT DATA 
            end
            valid_o     <= valid_i;                                     // VALID_OUT LOGIC
        end
    end
endmodule
