<CodeBlock language="verilog" editable>
`timescale 1ns/1ps

module sync_fifo_tb;

parameter DATA_WIDTH = 8;
    parameter DEPTH = 16;

reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] data_in;

wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;
    wire [$clog2(DEPTH+1)-1:0] count;

    integer i;

sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty),
        .count(count)
    );

    always #5 clk = ~clk;

    initial begin

$dumpfile("fifo.vcd");
        $dumpvars(0, sync_fifo_tb);

clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

#12;
        rst = 0;

// Write data into FIFO
        for (i = 0; i<DEPTH; i = i + 1) begin
            @(negedge clk);
            wr_en = 1;
            data_in = i + 8'h10;
        end

@(negedge clk);
        wr_en = 0;

#1;
        $display("FIFO FULL = %b", full);
        $display("FIFO COUNT = %d", count);

// Read data from FIFO
        for (i = 0; i<DEPTH; i = i + 1) begin
            @(negedge clk);
            rd_en = 1;

@(posedge clk);
            #1;
            $display("READ DATA = %h", data_out);
        end

@(negedge clk);
        rd_en = 0;

#1;
        $display("FIFO EMPTY = %b", empty);
        $display("FIFO COUNT = %d", count);

#20;
        $finish;

    end

endmodule
