// APB SLAVE 
module apb_slave #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 32,
    parameter REG_COUNT  = 4
)(
    input                      PCLK,
    input                      PRESETn,
    input      [ADDR_WIDTH-1:0] PADDR,
    input                      PSEL,
    input                      PENABLE,
    input                      PWRITE,
    input      [DATA_WIDTH-1:0] PWDATA,
    output reg [DATA_WIDTH-1:0] PRDATA,
    output reg                 PREADY,
    output reg                 PSLVERR
);

    reg [DATA_WIDTH-1:0] registers[0:REG_COUNT-1];
    integer i;

    wire valid_addr = (PADDR < REG_COUNT * 4) && (PADDR[1:0] == 2'b00);

    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            for (i = 0; i < REG_COUNT; i = i + 1)
                registers[i] <= 0;
            PRDATA  <= 0;
            PREADY  <= 1;
            PSLVERR <= 0;
        end else begin
            PREADY  <= 1;
            PSLVERR <= 0;
            if (PSEL && PENABLE) begin
                if (!valid_addr) begin
                    PSLVERR <= 1;
                    PRDATA  <= 0;
                end else if (PWRITE) begin
                    registers[PADDR[ADDR_WIDTH-1:2]] <= PWDATA;
                    PRDATA <= 0;
                end else begin
                    PRDATA <= registers[PADDR[ADDR_WIDTH-1:2]];
                end
            end else if (!PSEL) begin
                PRDATA <= 0;
            end
        end
    end

endmodule
