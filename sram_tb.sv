
`timescale 1ns/1ps

module sram_tb;

    // DUT signals
    logic clk;
    logic rst;
    logic we;
    logic [3:0] addr;
    logic [7:0] din;
    logic [7:0] dout;

    // Reference memory
    logic [7:0] ref_mem [0:15];

    // Test counters
    integer total_checks = 0;
    integer errors = 0;

    integer i;
    integer j;
    integer rand_addr;
    integer rand_we;
    integer rand_data;

    // DUT instantiation
    sram dut (
        .clk  (clk),
        .rst  (rst),
        .we   (we),
        .addr (addr),
        .din  (din),
        .dout (dout)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Waveform generation
    initial begin
        $dumpfile("sram_waveform.vcd");
        $dumpvars(0, sram_tb);
    end

    // Monitor at every positive clock edge
    always @(posedge clk) begin
        #1;

        if (rst) begin
            $display(
                "[POSEDGE] TIME=%0t | RESET | ADDR=%h DIN=%h DOUT=%h",
                $time, addr, din, dout
            );
        end
        else if (we) begin
            $display(
                "[POSEDGE] TIME=%0t | WRITE | ADDR=%h DIN=%h DOUT=%h",
                $time, addr, din, dout
            );
        end
        else begin
            $display(
                "[POSEDGE] TIME=%0t | READ  | ADDR=%h DIN=%h DOUT=%h",
                $time, addr, din, dout
            );
        end
    end

    // Compare expected and actual output
    task automatic check_data(
        input logic [7:0] expected,
        input string test_name
    );
        begin
            #1;
            total_checks = total_checks + 1;

            if (dout === expected) begin
                $display(
                    "[PASS] %s | Expected=%h Actual=%h",
                    test_name, expected, dout
                );
            end
            else begin
                $display(
                    "[FAIL] %s | Expected=%h Actual=%h",
                    test_name, expected, dout
                );
                errors = errors + 1;
            end
        end
    endtask

    // Write operation
    task automatic write_mem(
        input logic [3:0] address,
        input logic [7:0] data
    );
        begin
            @(negedge clk);

            rst  = 0;
            we   = 1;
            addr = address;
            din  = data;

            // Write occurs at positive edge
            @(posedge clk);
            #1;

            // Update reference memory
            ref_mem[address] = data;

            // DOUT must be zero during write mode
            check_data(8'h00, "Write output disabled");

            @(negedge clk);

            // Change to read mode
            we = 0;
            din = 8'h00;

            // Verify newly written data
            check_data(data, "Write verification");
        end
    endtask

    // Asynchronous read operation
    task automatic read_mem(
        input logic [3:0] address
    );
        logic [7:0] expected;

        begin
            @(negedge clk);

            rst  = 0;
            we   = 0;
            addr = address;
            din  = 8'h00;

            // Read expected data from reference memory
            expected = ref_mem[address];

            // Check without waiting for a positive edge
            check_data(expected, "Memory read");
        end
    endtask

    // Main test sequence
    initial begin

        $display("\n========================================");
        $display("       SINGLE PORT SRAM TEST");
        $display("========================================");

        // Initialize signals
        rst  = 1;
        we   = 0;
        addr = 0;
        din  = 0;

        // Initialize reference memory
        for (i = 0; i < 16; i = i + 1) begin
            ref_mem[i] = 8'h00;
        end

        // TEST 1: RESET
        $display("\n--- TEST 1: RESET ---");

        repeat (2) @(posedge clk);
        check_data(8'h00, "Reset output");

        @(negedge clk);
        rst = 0;

        // Initialize all DUT memory locations
        $display("\n--- INITIALIZE MEMORY ---");

        for (i = 0; i < 16; i = i + 1) begin
            write_mem(i[3:0], 8'h00);
        end

        // TEST 2: SINGLE WRITE AND READ
        $display("\n--- TEST 2: SINGLE WRITE AND READ ---");

        write_mem(4'h2, 8'hA5);
        read_mem(4'h2);

        // TEST 3: MULTIPLE WRITE AND READ
        $display("\n--- TEST 3: MULTIPLE WRITE AND READ ---");

        write_mem(4'h0, 8'h11);
        write_mem(4'h1, 8'h22);
        write_mem(4'h3, 8'h44);
        write_mem(4'h4, 8'h55);

        read_mem(4'h0);
        read_mem(4'h1);
        read_mem(4'h3);
        read_mem(4'h4);

        // TEST 4: ADDRESS OVERWRITE
        $display("\n--- TEST 4: ADDRESS OVERWRITE ---");

        write_mem(4'h2, 8'h5A);
        read_mem(4'h2);

        // TEST 5: DATA ISOLATION
        $display("\n--- TEST 5: DATA ISOLATION ---");

        write_mem(4'h5, 8'hF0);

        read_mem(4'h2);
        read_mem(4'h5);

        // TEST 6: RESET BLOCKS WRITE
        $display("\n--- TEST 6: RESET BLOCKS WRITE ---");

        @(negedge clk);

        rst  = 1;
        we   = 1;
        addr = 4'h5;
        din  = 8'hFF;

        @(posedge clk);
        #1;

        check_data(8'h00, "Output disabled during reset");

        @(negedge clk);

        rst = 0;
        we  = 0;
        din = 0;

        // Previously stored F0 must remain unchanged
        read_mem(4'h5);

        // TEST 7: RANDOMIZED OPERATIONS
        $display("\n--- TEST 7: RANDOMIZED OPERATIONS ---");

        for (i = 0; i < 20; i = i + 1) begin

            rand_addr = $urandom_range(0, 15);
            rand_we   = $urandom_range(0, 1);
            rand_data = $urandom;

            if (rand_we == 1) begin

                $display(
                    "\n[RANDOM WRITE] ADDR=%h DATA=%h",
                    rand_addr[3:0], rand_data[7:0]
                );

                write_mem(
                    rand_addr[3:0],
                    rand_data[7:0]
                );

            end
            else begin

                $display(
                    "\n[RANDOM READ] ADDR=%h",
                    rand_addr[3:0]
                );

                read_mem(rand_addr[3:0]);

            end

        end

        // TEST 8: FINAL MEMORY VERIFICATION
        $display("\n--- TEST 8: FINAL MEMORY VERIFICATION ---");

        for (j = 0; j < 16; j = j + 1) begin
            read_mem(j[3:0]);
        end

        // FINAL SUMMARY
        $display("\n========================================");
        $display("             TEST SUMMARY");
        $display("========================================");

        $display("Total Checks : %0d", total_checks);
        $display("Errors       : %0d", errors);

        if (errors == 0) begin
            $display("\n*** ALL TESTS PASSED ***");
        end
        else begin
            $display("\n*** TEST FAILED ***");
        end

        $display("========================================");

        $finish;
    end

endmodule
