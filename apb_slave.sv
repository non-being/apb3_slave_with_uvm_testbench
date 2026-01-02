timeunit 1ns;
timeprecision 100ps;

module apb_slave #(
    parameter ADDR_WIDTH = 4,
    parameter DATA_WIDTH = 32)
  (
    // APB interface
    apb_if.apb apb   
  );
  
typedef enum logic [1:0] { IDLE, SETUP, ACCESS } state_t;
state_t state_current, state_next;

// Indexing register address
localparam REG_NUM = 4;
localparam INDEX_LSB = $clog2(DATA_WIDTH/8);
localparam INDEX_MSB = ($clog2(REG_NUM) + INDEX_LSB - 1);

logic [DATA_WIDTH-1:0] apb_reg[REG_NUM];

// Transfers
logic tf_write, tf_read;
assign tf_write = apb.PSEL && apb.PWRITE;
assign tf_read = apb.PSEL && ~apb.PWRITE;

// Sequence control
  always_ff @(posedge apb.PCLK or negedge apb.PRESETn) begin
    if (!apb.PRESETn) begin
        state_current <= IDLE;
        apb_reg[0] <= '0;
        apb_reg[1] <= '0;
      	apb_reg[2] <= '0;
      	apb_reg[3] <= '0;
        apb.PREADY <= 1'b1;
        apb.PSLVERR <= 1'b0;
        end
    else begin
      state_current <= state_next;
      if (state_current == SETUP)
        if (tf_write && apb.PENABLE) begin
          case (apb.PADDR[INDEX_MSB:INDEX_LSB])
            0:  apb_reg[0] <= apb.PWDATA;
            1:  apb_reg[1] <= apb.PWDATA;
            2:  apb_reg[2] <= apb.PWDATA;
            3:  apb_reg[3] <= apb.PWDATA;
            default: ;
          endcase
        end
	end
end

always_comb begin
  // In case of latch inference: 
  // 	PRDATA = '0;
  //	state_next = IDLE;
  //	apb_reg[0] = '0;
  //	apb_reg[1] = '0;
  //	apb_reg[2] = '0;
  //	apb_reg[3] = '0;
    unique case (state_current)
        IDLE: begin
            if (tf_write || tf_read) 
                state_next = SETUP;
            end
        SETUP: begin
            state_next = ACCESS;
            if (tf_read && apb.PENABLE) begin
              case (apb.PADDR[INDEX_MSB:INDEX_LSB])
                0:  apb.PRDATA = apb_reg[0];
                1:  apb.PRDATA = apb_reg[1];
                2:  apb.PRDATA = apb_reg[2];
                3:  apb.PRDATA = apb_reg[3];
                default: ;
              endcase
            end
            end
        ACCESS: begin
          	if (apb.PREADY) begin
                if (tf_write || tf_read)
                    state_next = SETUP;
                else
                    state_next = IDLE;
            end
            end
        default: begin
            state_next = IDLE;
            end
    endcase
end
endmodule
