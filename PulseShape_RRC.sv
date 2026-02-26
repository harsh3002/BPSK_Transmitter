`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.02.2026 05:27:49
// Design Name: 
// Module Name: PulseShape_RRC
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


module PulseShape_RRC#(
            parameter DATA_WIDTH   = 16,
            parameter TAP_COUNT    = 65
)(
            //GLOBAL SIGNALS
            input                                clk_i,
            input                                rst_i,
            
            //INPUT SIGNALS
            input                                valid_i,
            input  logic signed [DATA_WIDTH-1:0] data_i,
            
            //OUTPUT SIGNALS
            output logic signed [DATA_WIDTH+1:0] data_o,
            output logic                         valid_o
    );
    
    //LOCALPARAM DECLARATION
    localparam TAPS           = (TAP_COUNT+1)/2;
    localparam ACC_WIDTH      = ((DATA_WIDTH+1)*2);
    localparam STAGE_ACC_WIDTH= (ACC_WIDTH + $clog2(TAPS))+2;
    localparam PIPELINE_DEPTH = 9;
    
    //INTERMEDIATE VARIABLES
    logic signed [DATA_WIDTH-1:0]     h_t               [(TAP_COUNT+1)/2] = '{8, 36, 54, 56, 39, 5, -39, -80, -104, -99, -60, 12, 104, 198, 266, 284, 232, 105, -90, -323, -550, -717, -768, -654, -345, 163, 842, 1638, 2474, 3256, 3896, 4314, 4459};
    logic signed [DATA_WIDTH:0]       p_sum_t           [TAPS];
    logic signed [ACC_WIDTH-1:0]      prod_t            [TAPS];
    logic signed [STAGE_ACC_WIDTH-1:0]stage0_t          [17];
    logic signed [STAGE_ACC_WIDTH-1:0]stage1_t          [9] ;
    logic signed [STAGE_ACC_WIDTH-1:0]stage2_t          [5] ;
    logic signed [STAGE_ACC_WIDTH-1:0]stage3_t          [3] ;
    logic signed [STAGE_ACC_WIDTH-1:0]stage4_t              ;
    logic signed [STAGE_ACC_WIDTH-1:0]final_temp            ;
    logic        [PIPELINE_DEPTH-1:0] out_valid_reg_t       ;
    logic signed [DATA_WIDTH-1:0]     delay_line_t      [TAP_COUNT];
    logic                             overflow_pos          ;
    logic                             overflow_neg          ;
    
    //LOGIC FOR DELAY LINE
    always @(posedge clk_i)begin
        if(rst_i)begin
            delay_line_t    <= '{default:'0};
        end
        else begin
            if(valid_i)begin
                delay_line_t[0] <= data_i;
                
                for(integer i = 1; i < TAP_COUNT ; i++)begin
                    delay_line_t[i] <= delay_line_t[i-1];
                end
            end
        end
    end
    
    //LOGIC FOR MIRROR COMP SUM
    always @(posedge clk_i)begin
        if(rst_i)begin
            p_sum_t <= '{default:'0};
        end
        else begin
            
            for(integer i = 0; i < TAPS-1 ; i++)begin
                p_sum_t[i]  <= delay_line_t[i] + delay_line_t[TAP_COUNT-i-1];
            end
            
            p_sum_t[TAPS-1] <= delay_line_t[TAPS-1];
            
        end
    end
    
    //LOGIC FOR PRODUCT COMP
    always @(posedge clk_i)begin
        if(rst_i)begin
            prod_t <= '{default:'0};
        end
        else begin
            for(int i = 0; i < TAPS ; i++)begin
                prod_t[i]  <= (h_t[i] * p_sum_t[i]);
            end
            
        end
    end
    
    //LOGIC FOR STAGES
    always @(posedge clk_i)begin
        if(rst_i)begin
            stage0_t <= '{default:'0};
        end
        else begin
            stage0_t[16]  <= prod_t[TAPS-1];
            for(integer i = 0; i <16 ; i++)begin
                stage0_t[i]   <= prod_t[i*2] + prod_t[i*2+1];
            end
        end
    end
    
    //LOGIC FOR STAGES
    always @(posedge clk_i)begin
        if(rst_i)begin
            stage1_t <= '{default:'0};
        end
        else begin
            stage1_t[8]  <= stage0_t[16];
            for(integer i = 0; i <8 ; i++)begin
                stage1_t[i]   <= stage0_t[i*2] + stage0_t[i*2+1];
            end
        end
    end
    
    //LOGIC FOR STAGES
    always @(posedge clk_i)begin
        if(rst_i)begin
            stage2_t <= '{default:'0};
        end
        else begin
            stage2_t[4]  <= stage1_t[8];
            for(integer i = 0; i <4 ; i++)begin
                stage2_t[i]   <= stage1_t[i*2] + stage1_t[i*2+1];
            end
        end
    end
    
    //LOGIC FOR STAGES
    always @(posedge clk_i)begin
        if(rst_i)begin
            stage3_t <= '{default:'0};
        end
        else begin
            stage3_t[2]  <= stage2_t[4];
            for(integer i = 0; i <2 ; i++)begin
                stage3_t[i]   <= stage2_t[i*2] + stage2_t[i*2+1];
            end
        end
    end
    
    //LOGIC FOR STAGES
    always @(posedge clk_i)begin
        if(rst_i)begin
            stage4_t <= '{default:'0};
        end
        else begin
            stage4_t   <= stage3_t[0] + stage3_t[1] + stage3_t[2];
        end
    end
    
    //LOGIC FOR OUTPUT 
    always @(posedge clk_i)begin
        if(rst_i)begin
            data_o          <= 0;
            out_valid_reg_t <= 0;
        end
        else begin
            if(overflow_pos) begin
                data_o          <= 18'sd131071;
            end
            else if(overflow_neg)begin
                data_o          <= -18'sd131072;
            end
            else begin
                data_o          <= final_temp;
            end
            out_valid_reg_t <= {out_valid_reg_t[PIPELINE_DEPTH-2:0],valid_i};
        end
    end
    
    //VALID LOGIC
    assign valid_o = out_valid_reg_t[PIPELINE_DEPTH-1];
    assign final_temp = stage4_t >>> 13;
    assign overflow_pos = ~final_temp[STAGE_ACC_WIDTH-1] & |final_temp[STAGE_ACC_WIDTH-2:17];
    assign overflow_neg =  final_temp[STAGE_ACC_WIDTH-1] & ~(&final_temp[STAGE_ACC_WIDTH-2:17]);
    
endmodule

