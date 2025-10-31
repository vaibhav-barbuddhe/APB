
class apb_monitor extends uvm_monitor;
  
  `uvm_component_utils(apb_monitor)
  
  virtual apb_if vif;
  
  apb_config apb_cfg;
  
  uvm_analysis_port #(apb_xtn) apb_mon_port;
  
  extern function new(string name = "apb_monitor", uvm_component parent);
    extern function void build_phase(uvm_phase phase);
      extern function void connect_phase(uvm_phase phase);
        extern task run_phase(uvm_phase phase);
          extern task collect_data();
            
            endclass	
            
            
            function apb_monitor::new(string name = "apb_monitor", uvm_component parent);
              super.new(name, parent);
              apb_mon_port = new("apb_mon_port", this);
            endfunction
            
            function void apb_monitor::build_phase(uvm_phase phase);
              super.build_phase(phase);
              if(!uvm_config_db#(apb_config)::get(this, "","apb_config", apb_cfg))
                
                `uvm_fatal("APB MON", "Cannot get Config data in monitor")
                
                endfunction 
                
                function void apb_monitor::connect_phase(uvm_phase phase);
                vif = apb_cfg.vif;
            endfunction
            
            
            task apb_monitor::run_phase(uvm_phase phase);
              
         forever  //after commenting "forever" Monitor is printing only once
           
                begin
                collect_data();
                end
            endtask
            
            task apb_monitor::collect_data();
              apb_xtn xtn;

              
              xtn = apb_xtn::type_id::create("xtn");
                
              //Collect protocol related signals
              

              wait(vif.penable==1);  //wait(vif.apb_mon_cb.penable==1)
              wait (vif.pready==1); //wait(vif.apb_mon_cb.pready==1)
              
              xtn.Paddr = vif.paddr;
              xtn.Pwdata = vif.pwdata;
              xtn.Pwrite = vif.pwrite;
              xtn.Prdata = vif.prdata;
              xtn.Pselx  = vif.psel;
              xtn.Penable = vif.penable;
              xtn.Pready  = vif.pready;
              xtn.Pslverr = vif.pslverr;
              
            //  repeat(2)
            //   @(vif.apb_drv_cb);
              $display("DATA FROM APB MONITOR");
        `uvm_info("APB_MONITOR","APB MONITOR DATA", UVM_MEDIUM)
                 xtn.print();
              
              apb_mon_port.write(xtn);
                            
              @(vif.apb_drv_cb);
            endtask
            