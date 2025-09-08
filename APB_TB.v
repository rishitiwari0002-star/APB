// APB TESTBENCH
`timescale 1ns/1ps

module apb_tb;

    parameter ADDR_WIDTH = 8;
    parameter DATA_WIDTH = 32;

    // Signals
    reg                   PCLK;
    reg                   PRESETn;
    wire [ADDR_WIDTH-1:0] PADDR;
    wire                  PSEL;
    wire                  PENABLE;
    wire                  PWRITE;
    wire [DATA_WIDTH-1:0] PWDATA;
    wire [DATA_WIDTH-1:0] PRDATA;
    wire                  PREADY;
    wire                  PSLVERR;

    // Master control
    reg [ADDR_WIDTH-1:0]  m_addr;
    reg [DATA_WIDTH-1:0]  m_wdata;
    reg                   m_write;
    reg                   m_start;
    wire                  m_busy;
    wire                  m_done;
    wire [DATA_WIDTH-1:0] m_rdata;

    // Instantiate slave
    apb_slave #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) u_apb_slave (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(PADDR),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );

    // Instantiate master
    apb_master #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) u_apb_master (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(PADDR),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR),
        .busy(m_busy),
        .done(m_done),
        .rdata(m_rdata)
    );

    // Clock generation
    initial PCLK = 0;
    always #5 PCLK = ~PCLK;

    // Reset
    initial begin
        PRESETn = 0;
        #25;
        PRESETn = 1;
    end

    // Test procedure
    initial begin
        @(posedge PRESETn);

        // Write 0xCAFEBABE to address 0x00
        apb_write(8'h00, 32'hCAFEBABE);
        // Read back from address 0x00
        apb_read(8'h00);

        // More cases: write/read other addresses if slave supports them

        #100;
        $finish;
    end

    // APB master tasks
    task apb_write(input [ADDR_WIDTH-1:0] addr, input [DATA_WIDTH-1:0] wdata);
        begin
            m_addr  = addr;
            m_wdata = wdata;
            m_write = 1;
            m_start = 1;
            @(posedge PCLK);
            m_start = 0;
            wait (m_done);
            $display("Write to 0x%02X: 0x%08X", addr, wdata);
        end
    endtask

    task apb_read(input [ADDR_WIDTH-1:0] addr);
        begin
            m_addr  = addr;
            m_write = 0;
            m_start = 1;
            @(posedge PCLK);
            m_start = 0;
            wait (m_done);
            $display("Read from 0x%02X: 0x%08X", addr, m_rdata);
        end
    endtask

endmodule

