`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.02.2026 19:48:17
// Design Name: 
// Module Name: BPSK_TX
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


module BPSK_TX#(
        parameter DATA_WIDTH = 16
)(
            //GLOBAL SIGNALS
            input                                   clk_i,
            input                                   rst_i,
            
            //INPUT SIGNALS
            input                                   bpsk_data_i,
            input                                   valid_i,
            
            //OUTPUT SIGNALS
            output logic signed [DATA_WIDTH+1:0]    tx_data_o,
            output logic                            ready_o,
            output logic                            valid_o
    );
    
    
    //INTERMEDIATE VARIBALES
    logic                         scrambler_data_o_t;
    logic                         scrambler_valid_o_t;
    logic signed [DATA_WIDTH-1:0] mapper_data_o_t;
    logic                         mapper_valid_o_t;
    logic                         upsampler_ready_o_t;
    logic signed [DATA_WIDTH-1:0] upsampler_data_o_t;
    logic                         upsampler_valid_o_t;      
    
    
    //MODULE INSTANTIATION
   
    //SCRAMBLER INSTANCE
    Bit_Scrambler scrambler_inst0(
            .clk_i(clk_i),
            .rst_i(rst_i),
            .valid_i(valid_i & upsampler_ready_o_t),
            .bit_data_i(bpsk_data_i),
            .bit_data_o(scrambler_data_o_t),
            .valid_o(scrambler_valid_o_t)
    );
    
    //MAPPER INSTANCE
    Bit_Mapper mapper_inst0(
            .clk_i(clk_i),
            .rst_i(rst_i),
            .valid_i(scrambler_valid_o_t & upsampler_ready_o_t),
            .bit_data_i(scrambler_data_o_t),
            .bit_data_o(mapper_data_o_t),
            .valid_o(mapper_valid_o_t)
    );
    
    //UPSAMPLER INSATNCE
    UpSampler upsampler_inst0(
            .clk_i(clk_i),
            .rst_i(rst_i),
            .valid_i(mapper_valid_o_t),
            .symbol_data_i(mapper_data_o_t),
            .bit_data_o(upsampler_data_o_t),
            .valid_o(upsampler_valid_o_t),
            .ready_o(upsampler_ready_o_t)
    );
    
    //RRC FILTER INSTANCE
    PulseShape_RRC rrc_inst0(
            //GLOBAL SIGNALS
            .clk_i(clk_i),
            .rst_i(rst_i),
            .valid_i(upsampler_valid_o_t),
            .data_i(upsampler_data_o_t),
            .data_o(tx_data_o),
            .valid_o(valid_o)
    );
    
    
    assign ready_o = upsampler_ready_o_t;
    
endmodule
