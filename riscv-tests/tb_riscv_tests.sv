`timescale 1ns/1ps
// Runs the riscv-tests rv32ui programs one after another on rv32_pipeline_top.
// A test reports by storing to 0xFFFFFFF0: 1 = pass, (test_number << 1) | 1 = fail.
module tb_riscv_tests;
    reg clk = 0;
    reg rst = 1;
    integer passed = 0, total = 0;

    rv32_pipeline_top dut (.clk(clk), .rst(rst));
    always #5 clk = ~clk;

    task run_test(input string name);
        integer i, cycles;
        reg done;
        begin
            @(negedge clk);
            rst = 1;
            repeat (3) @(negedge clk);
            for (i = 0; i < $size(dut.imem.mem); i = i + 1)     dut.imem.mem[i] = 32'h00000013;
            for (i = 0; i < $size(dut.data_mem.mem); i = i + 1) dut.data_mem.mem[i] = 32'h0;
            $readmemh({name, "_imem.mem"}, dut.imem.mem);
            $readmemh({name, "_dmem.mem"}, dut.data_mem.mem);
            @(negedge clk);
            rst = 0;
            done = 0;
            cycles = 0;
            total = total + 1;
            while (!done && cycles < 20000) begin
                @(negedge clk);
                cycles = cycles + 1;
                if (dut.data_mem.mem_write === 1'b1 && dut.data_mem.addr === 32'hFFFF_FFF0) begin
                    done = 1;
                    if (dut.data_mem.write_data === 32'd1) begin
                        passed = passed + 1;
                        $display("%s: PASS (%0d cycles)", name, cycles);
                    end else
                        $display("%s: FAIL at test %0d", name, dut.data_mem.write_data >> 1);
                end
            end
            if (!done) $display("%s: TIMEOUT", name);
        end
    endtask

    initial begin
        #1;
        if ($size(dut.imem.mem) < 1024) begin
            $display("ERROR: enlarge imem to reg [31:0] mem [0:4095] first");
            $finish;
        end
        run_test("add");
        run_test("addi");
        run_test("and");
        run_test("andi");
        run_test("auipc");
        run_test("beq");
        run_test("bge");
        run_test("bgeu");
        run_test("blt");
        run_test("bltu");
        run_test("bne");
        run_test("fence");
        run_test("jal");
        run_test("jalr");
        run_test("lb");
        run_test("lbu");
        run_test("ld_st");
        run_test("lh");
        run_test("lhu");
        run_test("lui");
        run_test("lw");
        run_test("or");
        run_test("ori");
        run_test("sb");
        run_test("sh");
        run_test("simple");
        run_test("sll");
        run_test("slli");
        run_test("slt");
        run_test("slti");
        run_test("sltiu");
        run_test("sltu");
        run_test("sra");
        run_test("srai");
        run_test("srl");
        run_test("srli");
        run_test("st_ld");
        run_test("sub");
        run_test("sw");
        run_test("xor");
        run_test("xori");
        $display("SUMMARY: %0d / %0d passed", passed, total);
        $finish;
    end
endmodule
