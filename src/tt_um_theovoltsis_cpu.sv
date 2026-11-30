`default_nettype none

(* blackbox *) (* keep *)
module thv_art ();
endmodule

module tt_um_theovoltsis_cpu(
    input  logic [7:0] ui_in,    
    output logic [7:0] uo_out,   
    input  logic [7:0] uio_in,   
    output logic [7:0] uio_out,  
    output logic [7:0] uio_oe,   
    input  logic       ena,      
    input  logic       clk,      
    input  logic       rst_n     
);

    
    assign uio_oe = {1'b1, {7{~ena}}};

  
    logic signed [7:0] sw_data;
    logic [3:0]        sw_opcode;
    logic [3:0]        sw_addr;
    logic              live_mode;
    
  
    logic [3:0]        alu_op_wire;
    logic signed [7:0] alu_operand_wire;
    logic signed [7:0] alu_result_wire;
    logic              overflow_wire;
    
    logic [3:0]        ram_addr_wire;
    logic              ram_we_wire;
    logic signed [7:0] ram_data_out_wire;
    
    logic signed [7:0] accumulator_wire;
    logic              overflow_flag_wire;

    logic              exec_en;
    logic [7:0]        vga_out_sig;

  
    assign sw_data   = ui_in[7:0];  
    assign sw_addr   = ui_in[3:0];  
    
    assign sw_opcode = uio_in[6:3]; 
    assign live_mode = uio_in[0];    
    
  
    assign uo_out    = uio_in[1] ? vga_out_sig : accumulator_wire;
    assign uio_out   = {overflow_flag_wire, 7'b0000000};

   
    ram u_ram (
        .clk      (clk),
        .we       (ram_we_wire),
        .addr     (ram_addr_wire),
        .data_in  (accumulator_wire),
        .data_out (ram_data_out_wire)
    );

    alu u_alu (
        .a        (accumulator_wire),
        .b        (alu_operand_wire),
        .opcode   (alu_op_wire),
        .a_out    (alu_result_wire),
        .overflow (overflow_wire)
    );

    controler u_controler (
        .clk          (clk),
        .rst_n        (rst_n),
        .live         (live_mode),       
        .opcode       (sw_opcode),       
        .add          (sw_addr),         
        .data         (sw_data),         
        .a_result     (alu_result_wire), 
        .a_overflow   (overflow_wire),   
        .ram_data     (ram_data_out_wire),
        .a_opcode     (alu_op_wire),     
        .ram_add      (ram_addr_wire),   
        .we           (ram_we_wire),     
        .a            (accumulator_wire),
        .overflow     (overflow_flag_wire),
        .alu_b        (alu_operand_wire),
        .exec_en      (exec_en)
    );

    vga_out u_vga (
        .clk        (clk),
        .rst_n      (rst_n),
        .exec_en    (exec_en),
        .opcode     (alu_op_wire),
        .op_a       (accumulator_wire),
        .op_b       (alu_operand_wire),
        .acc        (accumulator_wire),
        .overflow   (overflow_flag_wire),
        .vga_uo_out (vga_out_sig)
    );

    (* keep *)
    thv_art art_inst ();

endmodule
