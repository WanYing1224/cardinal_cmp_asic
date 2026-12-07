`timescale 1ns/10ps
module tb_arb;
  localparam QN = 32768;
  reg clk = 0, reset = 1, polarity = 0;
  reg ready_in = 1;
  reg [4:0] req_r = 5'b0;                         // {left,right,down,up,pe}
  wire gpe, gup, gdn, grt, glf;
  wire [63:0] dout; wire sout;
  router_output_ctrl dut (.clk(clk), .reset(reset), .polarity(polarity),
    .data_in_pe(64'h1), .data_in_up(64'h2), .data_in_down(64'h3), .data_in_right(64'h4), .data_in_left(64'h5),
    .req_in_pe(req_r[0]), .req_in_up(req_r[1]), .req_in_down(req_r[2]), .req_in_right(req_r[3]), .req_in_left(req_r[4]),
    .grant_out_pe(gpe), .grant_out_up(gup), .grant_out_down(gdn), .grant_out_right(grt), .grant_out_left(glf),
    .data_out(dout), .send_out(sout), .ready_in(ready_in));
  always #5 clk = ~clk;
  always @(posedge clk) polarity <= ~polarity;

  integer P [0:4], CYC, RDY, seed = 12345, seed2 = 777, seed3 = 99;
  integer cnt [0:4], head [0:4], tail [0:4];
  integer q [0:5*QN-1];
  integer grants [0:4], sumlat [0:4], maxlat [0:4], arrivals [0:4];
  integer cyc = 0, tot_grants = 0, lost = 0, req_cycles = 0, i, r, lat, rdyr;
  reg [4:0] g;
  reg [8*16:1] vname, scen;
  initial begin
    for (i=0;i<5;i=i+1) begin P[i]=0; cnt[i]=0; head[i]=0; tail[i]=0; grants[i]=0; sumlat[i]=0; maxlat[i]=0; arrivals[i]=0; end
    CYC = 20000; RDY = 100;
    if (!$value$plusargs("P0=%d", P[0])) P[0]=0;
    if (!$value$plusargs("P1=%d", P[1])) P[1]=0;
    if (!$value$plusargs("P2=%d", P[2])) P[2]=0;
    if (!$value$plusargs("P3=%d", P[3])) P[3]=0;
    if (!$value$plusargs("P4=%d", P[4])) P[4]=0;
    if (!$value$plusargs("CYC=%d", CYC)) CYC=20000;
    if (!$value$plusargs("RDY=%d", RDY)) RDY=100;
    if (!$value$plusargs("V=%s", vname)) vname="?";
    if (!$value$plusargs("S=%s", scen)) scen="?";
    repeat (4) @(posedge clk);
    reset <= 0;
  end
  always @(posedge clk) if (!reset) begin
    g = {glf, grt, gdn, gup, gpe};
    cyc = cyc + 1;
    if (|req_r) req_cycles = req_cycles + 1;
    if ((|req_r) && dut.target_buf_empty && !(|g)) lost = lost + 1;     // request waiting, buffer free, nothing granted
    for (i=0;i<5;i=i+1) if (g[i]) begin                                  // pop granted packet
      lat = cyc - q[i*QN + head[i]];
      head[i] = (head[i]+1) % QN; cnt[i] = cnt[i]-1;
      grants[i] = grants[i]+1; sumlat[i] = sumlat[i]+lat; if (lat>maxlat[i]) maxlat[i]=lat;
      tot_grants = tot_grants+1;
    end
    for (i=0;i<5;i=i+1) begin                                            // arrivals (same random stream for every variant)
      r = {$random(seed)} % 1000;
      if (r < P[i]) begin q[i*QN + tail[i]] = cyc; tail[i]=(tail[i]+1)%QN; cnt[i]=cnt[i]+1; arrivals[i]=arrivals[i]+1; end
    end
    rdyr = {$random(seed2)} % 100; ready_in <= (rdyr < RDY);
    for (i=0;i<5;i=i+1) req_r[i] <= (cnt[i] > 0);
    if (cyc == CYC) begin
      $display("RESULT %0s %0s cyc=%0d grants=%0d thr=%0d.%03d lost=%0d reqcyc=%0d | grants_pe=%0d up=%0d dn=%0d rt=%0d lf=%0d | avglat_pe=%0d.%02d up=%0d.%02d dn=%0d.%02d rt=%0d.%02d lf=%0d.%02d | maxlat_pe=%0d up=%0d dn=%0d rt=%0d lf=%0d | backlog=%0d,%0d,%0d,%0d,%0d",
        vname, scen, cyc, tot_grants, tot_grants/cyc, (tot_grants*1000/cyc)%1000, lost, req_cycles,
        grants[0],grants[1],grants[2],grants[3],grants[4],
        (grants[0]? sumlat[0]/grants[0]:0), (grants[0]? (sumlat[0]*100/grants[0])%100:0),
        (grants[1]? sumlat[1]/grants[1]:0), (grants[1]? (sumlat[1]*100/grants[1])%100:0),
        (grants[2]? sumlat[2]/grants[2]:0), (grants[2]? (sumlat[2]*100/grants[2])%100:0),
        (grants[3]? sumlat[3]/grants[3]:0), (grants[3]? (sumlat[3]*100/grants[3])%100:0),
        (grants[4]? sumlat[4]/grants[4]:0), (grants[4]? (sumlat[4]*100/grants[4])%100:0),
        maxlat[0],maxlat[1],maxlat[2],maxlat[3],maxlat[4], cnt[0],cnt[1],cnt[2],cnt[3],cnt[4]);
      $finish;
    end
  end
endmodule
