module processing_element #(
    parameter int DATA_WIDTH = 8,
    parameter int ACC_WIDTH  = 24
)(
    input  logic clk,
    input  logic reset,
    input  logic load,

    input  logic signed [DATA_WIDTH-1:0] a_in,
    input  logic signed [DATA_WIDTH-1:0] w_in,
    input  logic signed [ACC_WIDTH-1:0]  ps_in,

    output logic signed [ACC_WIDTH-1:0]  ps_out,
    output logic signed [DATA_WIDTH-1:0] a_out
);

    logic signed [DATA_WIDTH-1:0] weight;
    logic signed [2*DATA_WIDTH-1:0] product;


    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            ps_out <= '0;
            a_out <= '0;
            weight <= '0;
            product <= '0;
        end
        else begin
            if (load) begin
                weight <= w_in;
            end

            product <= a_in * weight;
            a_out <= a_in;
            ps_out <= ps_in + product;
        end
    end

endmodule
