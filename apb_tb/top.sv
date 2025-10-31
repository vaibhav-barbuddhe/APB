// Code your testbench here
// or browse Examples

import uvm_pkg::*;
 `include "apb_if.sv"
 `include "uvm_macros.svh"
 `include "apb_config.sv"
 `include "env_config.sv"
 `include "apb_xtn.sv"
 `include "apb_seqs.sv"
 `include "apb_sequencer.sv"
 `include "apb_driver.sv"
 `include "apb_monitor.sv"
 `include "apb_agent.sv"

 `include "virtual_sequencer.sv"
 `include "virtual_sequence.sv"
 `include "apb_scoreboard.sv"
 `include "env.sv"
 `include "test.sv"




module top();
  
//  import test_pkg::*;
  import uvm_pkg::*;
  bit clock;
//  bit resetn;
   
  initial
    begin
      clock = 1'b0;
      forever #10 clock = ~clock;
    end
  
  apb_if in0(clock); //Supplying clock to the interface
 
  
  /*
  initial
    begin
      resetn = 1'b0;
      #10;
      resetn = 1'b1;
    end
 */
  
  
  ///WRITE INTERFACE INSTANTIATION FOR APB DUT SIGNALS HERE///
  
  
  
  apb_reg_top DUV (.pclk(clock),     /////for clock, clock name in rtl and clock name in interface/top                                               module
                   
                   .resetn(in0.presetn),   ///First argument is DUT Signal name and second                                                             argument(in0.presetn) is of signals declared in interface file
                .paddr(in0.paddr),
                .pwdata(in0.pwdata),
                .prdata(in0.prdata),
                .pslverr(in0.pslverr),
                .pwrite(in0.pwrite),
                .psel(in0.psel),
                   .pen(in0.penable),
                .pready(in0.pready)
                );
     
  
  initial
     begin
       uvm_config_db#(virtual apb_if)::set(null,"*","apb_if",in0);
       
       //run_test(base_test); //Not executing from base_test name so  directly providing test name in run_test                                    like test_1, test_2 etc
       
       
        run_test("test1");     /////// Test-1 for Read-Write Operation/////
   //   run_test("test2");  ///// Test-2 for Read-Only Operation/////
       
       
  //     run_test("test3");       ///// Test-3 for Write-Only Operation/////
       
       
  //     run_test("test4");    //Test-4 for Write In Read-Only Register opertion =  PSLVERR /////                                                                                                     
          
    //   run_test("test5"); //////// Test-5 for Read From Write-Only Register Operation = PSLVERR/////
              
    //   run_test("apb_base_test");
  
     end
      
    initial 
    begin
    $dumpfile("dump.vcd");
      $dumpvars;
      #2000 $finish();
    end
             
endmodule
      