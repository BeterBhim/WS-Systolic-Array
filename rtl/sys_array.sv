module sys_array #(
    parameter int ROWS = 2, 
    parameter int COLS = 2, 
    parameter int DATA_WIDTH = 8,
    parameter int ACC_WIDTH = 24
)(

    input logic clk,
    input logic reset,
    input logic load,
    
    input logic [ROWS-1:0][DATA_WIDTH-1:0] a_in,
    input logic [ROWS-1:0][COLS-1:0][DATA_WIDTH-1:0] w_in,
    
    output logic [COLS-1:0][ACC_WIDTH-1:0] y_out

);

    logic [ROWS-1:0][COLS:0][DATA_WIDTH-1:0] a_wire; //horizontal
    logic [ROWS:0][COLS-1:0][ACC_WIDTH-1:0] ps_wire; //vertical (one before row, one between, one after)

    // inputs 
    for (genvar r = 0; r < ROWS; r++) begin : g_left
        assign a_wire[r][0] = a_in[r];
    end

    // partial sums 
    for(genvar c = 0; c < COLS; c++) begin : g_top_bottom
        assign ps_wire[0][c] = '0;
        assign y_out[c] = ps_wire[ROWS][c];
    end


    for (genvar r = 0; r < ROWS; r++) begin : g_row 
        for(genvar c = 0; c < COLS; c++) begin : g_col
            processing_element #(
                .DATA_WIDTH(DATA_WIDTH),
                .ACC_WIDTH(ACC_WIDTH)
            ) pe (
                .clk(clk), 
                .reset(reset),
                .load(load),
                .w_in(w_in[r][c]), 
                .a_in(a_wire[r][c]), 
                .a_out(a_wire[r][c+1]), 
                .ps_in(ps_wire[r][c]), 
                .ps_out(ps_wire[r+1][c])
            );
        end
    end



endmodule