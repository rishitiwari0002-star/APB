// APB MASTER 
module apb_master #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 32
)(
    input                    PCLK,
    input                    PRESETn,
    output reg [ADDR_WIDTH-1:0] PADDR,
    output reg               PSEL,
    output reg               PENABLE,
    output reg               PWRITE,
    output reg [DATA_WIDTH-1:0] PWDATA,
    input      [DATA_WIDTH-1:0] PRDATA,
    input                    PREADY,
    input                    PSLVERR
);

    // Master state machine states
    typedef enum logic [1:0] {
        IDLE,
        SETUP,
        ACCESS
    } state_t;

    state_t state, next_state;

    // Transaction control
    reg [ADDR_WIDTH-1:0] addr_reg;
    reg [DATA_WIDTH-1:0] wdata_reg;
    reg                  write_reg;
    reg                  start_reg;
    reg                  busy_reg;
    reg                  done_reg;
    reg [DATA_WIDTH-1:0] rdata_reg;

    // Public control interface (for testbench control)
    // Start a transaction: set start, address, wdata, write/read
    // Check done, get rdata for read
    // For simplicity, exposed as registers here
    assign busy = busy_reg;
    assign done = done_reg;
    assign rdata = rdata_reg;

    // State transition
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Main state machine
    always @(*) begin
        next_state = state;
        case (state)
            IDLE:   if (start_reg) next_state = SETUP;
            SETUP:  next_state = ACCESS;
            ACCESS: if (PREADY) next_state = IDLE;
        endcase
    end

    // APB signal driving and control
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PADDR   <= 0;
            PSEL    <= 0;
            PENABLE <= 0;
            PWRITE  <= 0;
            PWDATA  <= 0;
            busy_reg <= 0;
            done_reg <= 0;
            rdata_reg <= 0;
        end else begin
            case (state)
                IDLE: begin
                    PSEL    <= 0;
                    PENABLE <= 0;
                    busy_reg <= 0;
                    done_reg <= 0;
                    if (start_reg) begin
                        PADDR  <= addr_reg;
                        PWRITE <= write_reg;
                        PWDATA <= wdata_reg;
                        busy_reg <= 1;
                    end
                end
                SETUP: begin
                    PSEL    <= 1;
                    PENABLE <= 0;
                end
                ACCESS: begin
                    PENABLE <= 1;
                    if (PREADY) begin
                        if (!PWRITE)
                            rdata_reg <= PRDATA;
                        done_reg <= 1;
                    end
                end
            endcase
        end
    end

    // Transaction command interface (simple: set regs directly)
    // For easier TB usage, provide tasks in TB to set these signals

endmodule
