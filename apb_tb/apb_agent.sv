class apb_agent extends uvm_agent;
  
  `uvm_component_utils(apb_agent)
  
  apb_driver drvh;
  apb_monitor monh;
  apb_sequencer seqrh;
  
  apb_config apb_cfg;
  
  extern function new(string name = "apb_agent", uvm_component parent);
    extern function void build_phase(uvm_phase phase);
      extern function void connect_phase(uvm_phase phase);
        
        endclass
        
        function apb_agent::new(string name = "apb_agent", uvm_component parent);
          super.new(name, parent);
        endfunction 
        
        function void apb_agent::build_phase(uvm_phase phase);
          super.build_phase(phase);
          
          if(!uvm_config_db #(apb_config)::get(this, "", "apb_config", apb_cfg))
            `uvm_fatal(get_full_name(),"Cannot get Config Data in APB AGENT")
            
            monh = apb_monitor::type_id::create("monh", this);
          
          if(apb_cfg.is_active == UVM_ACTIVE)
            begin
              seqrh = apb_sequencer::type_id::create("seqrh", this);
              drvh  = apb_driver::type_id::create("drvh", this);
            end
        endfunction
        
        function void apb_agent::connect_phase(uvm_phase phase);
          drvh.seq_item_port.connect(seqrh.seq_item_export);
        endfunction