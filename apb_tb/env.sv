class env extends uvm_env;
  
  `uvm_component_utils(env)
  
  apb_agent apb_agt[];
  
  virtual_sequencer v_sequencer;
  apb_scoreboard sb;
  
  env_config m_cfg;
  
//  apb_config m_apb_agent_cfg[];
  
  extern function new(string name = "env", uvm_component parent);
  extern function void build_phase(uvm_phase phase);
  extern function void connect_phase(uvm_phase phase);
      
      endclass
      
    function env::new(string name = "env", uvm_component parent);
      super.new(name, parent);
    endfunction
    
    function void env::build_phase(uvm_phase phase);
      super.build_phase(phase);
      
    //  m_cfg = env_config::type_id::create("m_cfg");
      
      if(!uvm_config_db #(env_config)::get(this,"","env_config", m_cfg))
        `uvm_fatal("ENV CONFIG", "Cannot get the Config Database in Environment")
        
        if(m_cfg.has_apb_agent==1)
          begin
            apb_agt = new[m_cfg.no_of_apb_agents];
            
     foreach(apb_agt[i])
          begin
     uvm_config_db#(apb_config)::set(this,$sformatf("apb_agt[%0d]*",i),"apb_config",m_cfg.m_apb_cfg[i]);
            apb_agt[i] = apb_agent::type_id::create($sformatf("apb_agt[%0d]", i),this);
          end
          end
      
      if(m_cfg.has_virtual_sequencer)
        v_sequencer = virtual_sequencer::type_id::create("v_sequencer", this);
      
      if(m_cfg.has_scoreboard)
        sb = apb_scoreboard::type_id::create("sb", this);
      
      endfunction
    
    function void env::connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      
      foreach(v_sequencer.apb_seqrh[i])
        v_sequencer.apb_seqrh[i] = apb_agt[i].seqrh; //connection of virtual seqr to the physical seqr in agent;
      
      for(int i=0; i< m_cfg.no_of_apb_agents; i++)
        apb_agt[i].monh.apb_mon_port.connect(sb.apb_fifo[i].analysis_export); //connection of monitor in agent to scoreboard
      
    endfunction