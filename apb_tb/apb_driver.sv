
class apb_driver extends uvm_driver#(apb_xtn);
  
  `uvm_component_utils(apb_driver)
  
  virtual apb_if vif;
  
  apb_config apb_cfg;
  apb_xtn xtn;
  
  extern function new(string name = "apb_driver", uvm_component parent);
    extern function void build_phase(uvm_phase phase);
      extern function void connect_phase(uvm_phase phase);
        extern task run_phase(uvm_phase phase);
         extern task drive_reset();
          extern task driver (apb_xtn xtn);
            
     endclass
            
            
            function apb_driver::new(string name = "apb_driver", uvm_component parent);
              super.new(name, parent);
            endfunction
            
            function void apb_driver::build_phase(uvm_phase phase);
              super.build_phase(phase);
              
              if(!uvm_config_db#(apb_config)::get(this,"","apb_config",apb_cfg))
                `uvm_fatal("DRIVER CONFIG", "Cannot get Config Data in Driver")
                endfunction
                
                
                function void apb_driver::connect_phase(uvm_phase phase);
                vif = apb_cfg.vif;
            endfunction
            
            task apb_driver::run_phase(uvm_phase phase);
              super.run_phase(phase);
              
              drive_reset(); 
                                                      
              forever
                begin
              
                    
                  seq_item_port.get_next_item(req);
                  
                  //task call for reset signal
                  driver(req);
                  seq_item_port.item_done();

                end
            endtask
              
              
              task apb_driver::drive_reset();
                `uvm_info(get_full_name(), "Driving Reset", UVM_MEDIUM);
                
              begin  
              vif.presetn <=1'b0;  //make reset=0 and reset/initialize all signals to zero(0)
                           
              vif.psel <=1'b0;
              vif.penable <=1'b0;
              vif.paddr <=1'b0;
              vif.pwrite <=1'b0;
              vif.pwdata <=1'b0;
              vif.prdata <=1'b0;
                
               
             //  #20;
                             
              vif.presetn <=1'b1;                            
              end 
          endtask
              
              
           
            task apb_driver::driver(apb_xtn xtn);
                        
              `uvm_info(get_full_name(),"APB DRIVER", UVM_HIGH); 
              xtn.print();
              begin
             
              if(vif.presetn ==0)
               
                `uvm_info(get_type_name(),"Reset = 0, Initializing All Signals", UVM_MEDIUM)
                drive_reset();
                end
              
            ////Setup State Signals//////
              
         //////////////WRITE OPERATION///////////////     
              begin
                if(xtn.Pwrite)        //write operation
                  begin
                  $display("Write Operation From Driver");
                 
          //    @(vif.apb_drv_cb);
                    
                    @(posedge vif.clock);  //wait for 1 clock (1st Cycle after idle make psel = 1)
              vif.psel <=1'b1;
              vif.penable <=1'b0;
              vif.paddr <= xtn.Paddr;
              vif.pwrite <= xtn.Pwrite;    //write operation
              vif.pwdata <= xtn.Pwdata; 
              
              //@(vif.apb_drv_cb);
                    @(posedge vif.clock);  //wait for 1 clock (2nd Cycle make penb = 1)
                    
                    vif.penable <= 1'b1;
                    wait(vif.pready == 1'b1);
                    
                    @(posedge vif.clock);  //wait for 1 clock at least
                     @(posedge vif.clock);  
                    vif.penable <= 1'b0;
                    vif.pready <= 1'b0;
                    
                   
                  end
                                       
              else
                   begin               
                     
                ////////////READ-OPERATION/////////////     
                

                     
                     if (!xtn.Pwrite)   //Read operation
                $display("Read Operation From Driver ");
                     
               //   @(vif.apb_drv_cb);
                     
                     @(posedge vif.clock);  //wait for 1 clock(1st cycle after idle make psel = 1)
                     
              vif.psel <=1'b1;
              vif.penable <=1'b0;
              vif.paddr <= xtn.Paddr;
              vif.pwrite <= xtn.Pwrite; //Read operation   
                  
               //   @(vif.apb_drv_cb);
                     @(posedge vif.clock);   //wait for 1 clock(2nd cycle make penb = 1)
                  vif.penable <= 1'b1;
                  wait(vif.pready == 1'b1);
                     
                     @(posedge vif.clock);    //wait for 1 clock at least
                      @(posedge vif.clock);  
                     
                  vif.penable <=1'b0;
                  vif.pready  <=1'b0;
                     
                  xtn.print();
                  
                   end
              end
            endtask
            
              
              
              
              
            
            
            
            
              
              
