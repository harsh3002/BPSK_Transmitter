`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.02.2026 21:12:54
// Design Name: 
// Module Name: Bit_Scrambler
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


module Bit_Scrambler(
            //GLOBAL SIGNALS
            input           clk_i,
            input           rst_i,
            
            //INPUT SIGNALS
            input           valid_i,
            input           bit_data_i,
            
            //OUTPUT SIGNALS
            output logic    bit_data_o,
            output logic    valid_o
    );
    
    //LOCALPARAM DECLARATION
    localparam LFSR_SEED = 7'h5A;                                                   // DEFINE SEED VALUE FOR LFSR
    
    //INTERMEDIATE VARIABLES
    logic [6:0] lfsr_reg_t;                                                         // DECLARE LFSR REGISTER
    
    //LOGIC FOR SCRAMBLER
    always@(posedge clk_i)begin
        if(rst_i)begin
            lfsr_reg_t  <= LFSR_SEED;                                               // RESET LFSR_REG
            bit_data_o  <= 1'b0;                                                    // RESET OUTPUT TO 0
        end
        else begin
            if(valid_i) begin
                lfsr_reg_t  <= {lfsr_reg_t[5:0],bit_data_o};                        //UPDATE LFSR_REG 
                bit_data_o  <= bit_data_i ^ lfsr_reg_t[6] ^ lfsr_reg_t[3];          //XOR LFSR TAPS AND SEND IT AS OUTPUT
                        
            end    
            valid_o     <= valid_i;                                                 // VALID DATA OUT LOGIC
        end
    end                                             
    
endmodule
