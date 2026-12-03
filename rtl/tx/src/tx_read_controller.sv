`timescale 1ns / 10ps

module tx_read_controller import switch_pkg::*;#(
    parameter int FRAME_W = FRAME_NUM_W,
    parameter int LEN_W = FRAME_LEN_W,
    parameter int ADDR_W = FRAME_LEN_W
    )(
    input logic clk, n_rst,

    // Descriptor FIFO
    input logic fifo_empty,
    input logic [FRAME_W-1:0] fifo_frame,
    input logic [LEN_W-1:0] fifo_length,
    output logic fifo_pop,

    // Memory Arbiter
    output logic r_valid,
    input logic r_ready, r_done,
    output logic [FRAME_W-1:0] r_frame,
    output logic [ADDR_W-1:0] r_addr,
    input logic [31:0] r_data,

    // TX Controller
    output logic [7:0] tx_byte,
    output logic tx_valid,
    input logic tx_ready, 

    // Frame Control
    output logic frame_start,
    output logic frame_buffer_ready,
    output logic frame_data_done,
    output logic [FRAME_W-1:0] frame_num,
    output logic [LEN_W-1:0] frame_len,
    input logic tx_frame_complete
);

    typedef enum logic [1:0] {
        RD_IDLE,
        RD_REQUEST,
        RD_WAIT
    } state;

    state current, next;

    logic active; // Indicates that a frame is being transmitted and the controller is actively requesting data from memory.
    logic [LEN_W-1:0] data_length; // The number of bytes to be transmitted, excluding the FCS (4 bytes).
    logic [LEN_W-1:0] total_words; // The total number of 32-bit words to be transmitted, including the FCS (4 bytes).
    logic [LEN_W-1:0] words_requested; // The number of 32-bit words requested from memory so far.
    logic [LEN_W-1:0] bytes_sent; // The number of bytes sent to the TX controller so far.

    // 2-word Buffer for Continuous Transmission
    logic [31:0] word_mem [0:1];
    logic rd_ptr, wr_ptr;
    logic [1:0] word_count;
    logic [1:0] byte_index;

    logic [31:0] selected_word;
    logic capture_word; // Flags to capture a word from memory and to pop a word from the buffer.
    logic consume_byte; // Flags to consume a byte from the buffer and to pop a word from the buffer.
    logic last_byte; // Flags that the last byte of the frame has been sent to the TX controller.
    logic pop_word; // Flags to pop a word from the buffer when the last byte of the word has been sent to the TX controller.

    assign fifo_pop = !active && (current == RD_IDLE) && !fifo_empty;
    // Conditions to start transmission: controller is idle, FIFO has available frame descriptors, and the TX controller is ready to accept a new frame.

    // Memory Read FSM
    always_comb begin
        next = current;
        case (current)
            RD_IDLE: begin
                // If words are requested and the TX controller is ready, transition to RD_REQUEST to request the next word from memory.
                if (active && words_requested < total_words && word_count < 2)
                    next = RD_REQUEST;
            end

            RD_REQUEST: begin
                // If the memory request is accepted, transition to RD_WAIT to wait for the word to be returned.
                if (r_valid && r_ready)
                    next = RD_WAIT;
            end

            RD_WAIT: begin
                // If the word has been returned, transition back to RD_IDLE to either request the next word or wait for the TX controller to consume a byte.
                if (r_done)
                    next = RD_IDLE;
            end
            default: next = RD_IDLE;
        endcase
    end

    // Memory arbiter connections
    assign r_valid = active && (current == RD_REQUEST);
    assign r_frame = frame_num;
    assign r_addr = ADDR_W'(words_requested);

    assign capture_word = active && (current == RD_WAIT) && r_done;

    // Buffer output
    assign tx_valid = active && (word_count != 0) && (bytes_sent < data_length);

    assign selected_word = word_mem[rd_ptr];

    always_comb begin
        tx_byte = '0;
        if (tx_valid) begin
            case (byte_index) 
                2'd0: tx_byte = selected_word[7:0];
                2'd1: tx_byte = selected_word[15:8];
                2'd2: tx_byte = selected_word[23:16];
                2'd3: tx_byte = selected_word[31:24];
                default: tx_byte = 8'h00;
            endcase
        end
    end
    
    assign consume_byte = tx_valid && tx_ready;

    assign last_byte = consume_byte && (bytes_sent == data_length - LEN_W'(1));

    assign pop_word = consume_byte && ((byte_index == 2'd3) || last_byte);

    assign frame_buffer_ready = active && (word_count == 2);

    // Sequential registers
    always_ff @(posedge clk, negedge n_rst) begin
        if (!n_rst) begin
            current <= RD_IDLE;
            active <= 1'b0;
            frame_num <= '0;
            frame_len <= '0;
            words_requested <= '0;
            bytes_sent <= '0;
            rd_ptr <= 1'b0;
            wr_ptr <= 1'b0;
            word_count <= '0;
            byte_index <= '0;
            frame_start <= 1'b0;
            frame_data_done <= 1'b0;
            data_length <= '0;
            total_words <= '0;
            word_mem[0] <= '0;
            word_mem[1] <= '0;
        end
        else begin
            current <= next;
            
            frame_start <= 1'b0;
            frame_data_done <= 1'b0;

            // Load Next Frame
            if (fifo_pop) begin
                active <= 1'b1;
                frame_num <= fifo_frame;
                frame_len <= fifo_length;
                words_requested <= '0;
                bytes_sent <= '0;

                rd_ptr <= 1'b0;
                wr_ptr <= 1'b0;
                word_count <= '0;
                byte_index <= '0;

                // Data Length ignores FCS.
                if (fifo_length >= LEN_W'(4)) begin
                    data_length <= fifo_length - LEN_W'(4);
                    total_words <= (fifo_length - LEN_W'(1)) >> 2;
                end
                else begin
                    data_length <= '0;
                    total_words <= '0;
                end

                frame_start <= 1'b1;
            end
            else if (active) begin

                // Accepted memory request
                if (r_valid && r_ready)
                    words_requested <= words_requested + 1'b1;

                // Capture returned word
                if (capture_word) begin
                    word_mem[wr_ptr] <= r_data;
                    wr_ptr <= ~wr_ptr;
                end

                // Byte accepted by TX Controller
                if (consume_byte) begin
                    bytes_sent <= bytes_sent + 1'b1;

                    if (pop_word) begin
                        rd_ptr <= ~rd_ptr;
                        byte_index <= '0;
                    end
                    else begin
                        byte_index <= byte_index + 1'b1;
                    end

                    if (last_byte)
                        frame_data_done <= 1'b1;
                end

                // Mini-FIFO Buffer Logic
                case ({capture_word, pop_word})
                    2'b10: word_count <= word_count + 1'b1;
                    2'b01: word_count <= word_count - 1'b1;
                    default: ;
                endcase

                // End of Frame Read
                if (tx_frame_complete)
                    active <= 1'b0;
            end
        end
    end

endmodule
