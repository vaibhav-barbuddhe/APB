class apb_scoreboard extends uvm_scoreboard;
  
  `uvm_component_utils(apb_scoreboard)
  
  uvm_tlm_analysis_fifo #(apb_xtn) apb_fifo[];
  
  apb_xtn apb_data;
  
  apb_xtn apb_cov_data;
  
  env_config m_cfg;
  
  bit[31:0] ref_model[int];   //Reference model, created as associative array
  
  int transaction_inc, transaction_dec;
  int match, mismatch;
  
  
  covergroup cg1;
    option.per_instance = 1;
    
    ///specify bins to cover in this covergroup
    
    
    ADDRESS : coverpoint apb_data.Paddr{
      bins b1 = {32'h00};
      bins b2 = {32'h04};
      bins b3 = {32'h08};
      bins b4 = {32'h0c};
      bins b5 = {32'h10};
      bins b6 = {32'h14};
     }
    
    WRITE_D : coverpoint apb_data.Pwrite{
      bins w = {1'b1};
      bins r = {1'b0};
      bins wr_w = (1'b1[*5]);  //write= should be 1 for 5 clk for bin to hit,                                  otherwise, excluded
      bins wr_r = (1'b1 => 1'b0); //write transits from 1 to 0
      bins rd_r = (1'b0[*5]);   // write = should be 0 for 5 clk for bin to                                      hit, otherwise, excluded
    } 
    
    SEL_S : coverpoint apb_data.Pselx{
      bins slave_select = {1'b1};
      bins no_slave     = {1'b0};
    }
    
    READY_S : coverpoint apb_data.Pready{
    
      bins slave_ready = {1'b1};
    }
    
    SLVERR : coverpoint apb_data.Pslverr{
      bins low = {1'b0};
      bins high = {1'b1};
    }
    
    ENABLE : coverpoint apb_data.Penable{
      bins enable = {1'b1};
    }
    
    SEL_S_X_ENABLE : cross SEL_S, ENABLE;
    ENABLE_X_READY_S : cross ENABLE, READY_S;
    
   
    
  endgroup
  
  
  
  extern function new(string name = "apb_scoreboard", uvm_component parent);
    extern function void build_phase(uvm_phase phase);
      extern task run_phase(uvm_phase phase);
        extern function void check_data(apb_xtn apb_data);
          extern function void compare_data(apb_xtn apb_comp);
            extern function void overall_coverage();
     
    endclass
    
    function apb_scoreboard::new(string name = "apb_scoreboard", uvm_component parent);
     super.new(name, parent);
      
      //////Reference Data///////////
      
      
      ref_model[32'h00] = 32'h0;
      ref_model[32'h04] = 32'h10;
      ref_model[32'h08] = 32'h20;
      ref_model[32'h0c] = 32'h40;
      ref_model[32'h10] = 32'h00;
      ref_model[32'h14] = 32'h00;
      
      ref_model[32'h0000_0000] = 32'h0;
      ref_model[32'h0000_0004] = 32'h10;
      ref_model[32'h0000_0008] = 32'h20;
      ref_model[32'h0000_000C] = 32'h40;
      ref_model[32'h0000_0010] = 32'h00;
      ref_model[32'h0000_0014] = 32'h00;
      
        
      //create object for the handle of covergroup
      cg1 = new();
      
      //create object for the handle of cov data;
      apb_cov_data = new();
      
    endfunction
    
    function void apb_scoreboard::build_phase(uvm_phase phase);
      super.build_phase(phase);
      
      if(!uvm_config_db #(env_config)::get(this, "","env_config",m_cfg))
        `uvm_fatal("SCOREBOARD CONFIG", "Cannot get config class in scoreboard")
       
        apb_fifo = new[m_cfg.no_of_apb_agents];
      
      foreach(apb_fifo[i])
        
        apb_fifo[i] = new($sformatf("apb_fifo[%0d]", i),this);
      
    endfunction
     
     
      task apb_scoreboard::run_phase(uvm_phase phase);
        super.run_phase(phase);
        
        fork
          begin
            forever
              begin
                apb_fifo[0].get(apb_data);                
                $display("Getting data from APB Scoreboard");
                apb_data.print();
                transaction_inc++;
             //   apb_cov_data = apb_data;
                $display("==========SB RUN PHASE==========");
                check_data(apb_data);
                cg1.sample();
                overall_coverage();
              end
          end
        join
      endtask
      
      function void apb_scoreboard::check_data(apb_xtn apb_data);
        
        if(apb_data.Pwrite)
        begin
          ref_model[apb_data.Paddr] = apb_data.Pwdata;
          $display("FROM SCOREBOARD CHECK DATA FUNCTION");
          
          `uvm_info(get_type_name(),$sformatf("---------WRITE---------"), UVM_LOW)
          `uvm_info(get_type_name(), $sformatf("PADDRESS : %0h", apb_data.Paddr), UVM_LOW)
          `uvm_info(get_type_name(), $sformatf("PWDATA : %0h", apb_data.Pwdata), UVM_LOW)
          
          transaction_inc++;
          
        end
          else if(!apb_data.Pwrite)
         begin
           if(ref_model.exists(apb_data.Paddr))
             begin
               apb_data.Prdata = ref_model[apb_data.Paddr];
               
               `uvm_info(get_type_name(), $sformatf("=======MATCHED READ DATA======="), UVM_LOW)
               `uvm_info(get_type_name(), $sformatf("PADDRESS : %0h", apb_data.Paddr), UVM_LOW)
               `uvm_info(get_type_name(), $sformatf("PRDATA : %0h", apb_data.Prdata), UVM_LOW)
               
               transaction_dec++;
               match++;
               `uvm_info(get_type_name(), "TOTAL MATCHED VALUES", UVM_MEDIUM)
             end
           else
             `uvm_info(get_type_name(),$sformatf("NO DATA IN PADDR"), UVM_LOW)
             end
             
             else if(apb_data.Pwrite)
               begin
                 if(ref_model.exists(apb_data.Paddr))
               begin
                 if(ref_model[apb_data.Paddr] != apb_data.Pwdata)
       `uvm_error(get_type_name(), $sformatf("Write Mismatch data : ADDR : %0h, Expected : %0h, Actual : %0h",apb_data.Paddr, ref_model[apb_data.Paddr], apb_data.Pwdata))
                   
                   mismatch++;
                 `uvm_info(get_type_name(),"TOTAL MISMATCH DATA VALUES", UVM_MEDIUM)
               end
               end        
      endfunction
      
      function void apb_scoreboard::compare_data(apb_xtn apb_comp);
        
        apb_xtn data1;
        check_data(data1);
        
        if(apb_comp.compare(data1))
          begin
            $display("===========FROM SCOREBOARD COMPARE DATA FUNCTION===========");
            `uvm_info(get_type_name(), $sformatf("MATCHED DATA FROM SCOREBOARD"), UVM_MEDIUM )
          end
        else
          `uvm_error(get_type_name(), $sformatf("DATA MISMATCHED FROM SCOREBOARD, EXPECTED : \n %0s, RECEIVED : \n %0s", apb_comp.sprint(), data1.sprint()))
          endfunction
      
          
          function void apb_scoreboard::overall_coverage();
        $display("--------------Overall Coverage Values--------------");
        
        $display("ADDRESS Coverpoint Coverage : %0f", cg1.ADDRESS.get_coverage());
        
        $display("WRITE SIGNAL Coverpoint Coverage : %0f", cg1.WRITE_D.get_coverage());
        
        $display("PSELECT SIGNAL Coverpoint Coverage : %0f", cg1.SEL_S.get_coverage());
        
        $display("READY SIGNAL Coverpoint Coverage : %0f", cg1.READY_S.get_coverage());
        
        $display("PSLVERR SIGNAL Coverpoint Coverage : %0f", cg1.SLVERR.get_coverage());
        
        $display("PENABLE SIGNAL Coverpoint Coverage : %0f", cg1.ENABLE.get_coverage());
        
        $display("==================================================");
        
        $display("Total Overall Coverage : %0f", $get_coverage());
        
      endfunction
        
      
      
      
      
      

      
      