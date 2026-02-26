`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.02.2026 16:45:47
// Design Name: 
// Module Name: UpSampler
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


module UpSampler#(
            parameter DATA_WIDTH   = 16,
            parameter SAMPLE_COUNT = 8 
)(
            //GLOBAL SIGNALS
            input                                clk_i,
            input                                rst_i,
            
            //INPUT SIGNALS
            input                                valid_i,
            input  logic signed [DATA_WIDTH-1:0] symbol_data_i,
            
            //OUTPUT SIGNALS
            output logic signed [DATA_WIDTH-1:0] bit_data_o,
            output logic                         valid_o,
            output logic                         ready_o
    );
    
    //LOCAL PARAMETER DECLARATION
    localparam COUNT_BIT = $clog2(SAMPLE_COUNT);                                        //CONGIFURABLE SAMPLE_COUNTER WIDTH
    
    //INTERMEDIATE VARIABLES 
    logic signed [DATA_WIDTH-1:0]   symbol_reg_t;                                       //INPUT SYMBOL REGISTER
    logic        [COUNT_BIT-1:0]    count_reg_t;                                        //COUNTER DECLARATION
    logic                           busy_t;                                             //DECLARATION FOR BUSY FLAG 
    
    
    //LOGIC FOR UPSAMPLING
    always@(posedge clk_i) begin
        if(rst_i)begin
            bit_data_o  <= 0;
            ready_o     <= 1;
            valid_o     <= 0;
            symbol_reg_t<= 0;
            count_reg_t <= 0;
            busy_t      <= 0;
        end
        else begin
            if(valid_i & !busy_t)begin
                count_reg_t <= 0;
                valid_o     <= 1;
                bit_data_o  <= symbol_data_i;
                busy_t      <= 1;
            end
            else if(busy_t)begin
                count_reg_t <= count_reg_t + 1'b1;
                valid_o     <= (count_reg_t == SAMPLE_COUNT-1) ? 1'b0 : 1;
                bit_data_o  <= 'd0;
                busy_t      <= (count_reg_t == SAMPLE_COUNT-1) ? 1'b0 : 1;
            end
            else begin
                count_reg_t <= 0;
                valid_o     <= 0;
                bit_data_o  <= 'd0;
                busy_t      <= 1'b0;
            end
        end
    end
    
    assign ready_o = !busy_t;
endmodule
