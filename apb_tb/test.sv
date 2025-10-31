class base_test extends uvm_test;
  `uvm_component_utils(base_test)
  
  env envh;
  env_config m_tb_cfg;
  
  apb_config apb_agent_cfg[];
  
  int no_of_duts = 1;
  int has_apb_agent = 1;
  int has_scoreboard = 1;
  int has_virtual_sequencer = 1;
  int has_no_of_apb_agents = 1;
  
    
  extern function new(string name = "base_test", uvm_component parent);
  extern function void build_phase(uvm_phase phase);
  extern function void end_of_elaboration_phase(uvm_phase phase); 
  extern function void config_protocol(); 
 //   extern  task run_phase(uvm_phase phase);
  
 
    endclass
  
    function base_test::new(string name = "base_test", uvm_component parent);
    super.new(name, parent);
  endfunction
    
  function void base_test::config_protocol();
      if(has_apb_agent)  
        begin
          apb_agent_cfg = new[no_of_duts];
          
    foreach(apb_agent_cfg[i]) 
      begin
      apb_agent_cfg[i] = apb_config::type_id::create($sformatf("apb_agent_cfg[%0d]", i));
          
   ///Get Virtual Interface from the TOP
          
          if(!uvm_config_db #(virtual apb_if)::get(this, "","apb_if",apb_agent_cfg[i].vif))
            `uvm_fatal("VIF CONFIG", "Cannot get the Config Database in Test, have you set it?");
          
          apb_agent_cfg[i].is_active = UVM_ACTIVE;
          
          m_tb_cfg.m_apb_cfg[i] = apb_agent_cfg[i];   ///assignment made from handle of apb_config in test to the handle of apb_config in the environment(m_apb_agent_cfg) using handle of env_config in test(m_tb_cfg)
          
        end
    end
    
    m_tb_cfg.no_of_duts = no_of_duts; //assigning no_of_duts from env_config                                           class to the no_of_duts of test
    m_tb_cfg.has_apb_agent = has_apb_agent; //
    m_tb_cfg.has_virtual_sequencer = has_virtual_sequencer;
    m_tb_cfg.has_no_of_apb_agents = has_no_of_apb_agents;
  endfunction
    
    
    
    function void base_test::build_phase(uvm_phase phase);
      super.build_phase(phase);
      
      m_tb_cfg = env_config::type_id::create("m_tb_cfg");
      
      if(has_apb_agent)
        m_tb_cfg.m_apb_cfg = new[no_of_duts];
      
      config_protocol();
          
      uvm_config_db#(env_config)::set(this,"*","env_config", m_tb_cfg);
      
      envh = env::type_id::create("envh", this);
      super.build();
      
      
    endfunction
      
    
    function void base_test::end_of_elaboration_phase(uvm_phase phase);
      super.end_of_elaboration_phase(phase);
      uvm_top.print_topology();
    endfunction
    
   /* 
    task base_test::run_phase(uvm_phase phase);
        super.run_phase(phase);
        vseq_wr = vseq_write_read::type_id::create("vseq_wr");
        vseq_r_only = vseq_read_only::type_id::create("vseq_r_only");
        vseq_w_only = vseq_write_only::type_id::create("vseq_w_only");
        vseq_wrrd_only = vseq_wr_in_rd_only::type_id::create("vseq_wrrd_only");
        vseq_rdwr_only = vseq_rd_fr_wr_only::type_id::create("vseq_rdwr_only");  
        
        phase.raise_objection(this);
        
         repeat(1)
            begin
              vseq_wr.start(envh.apb_agt[0].seqrh); 
              #50;
              vseq_r_only.start(envh.apb_agt[0].seqrh); 
              #50;
              vseq_w_only.start(envh.apb_agt[0].seqrh);
              #50;
              vseq_wrrd_only.start(envh.apb_agt[0].seqrh);
              #50;
              vseq_rdwr_only.start(envh.apb_agt[0].seqrh);
            end
        phase.drop_objection(this);
      endtask
    */
    
    ///// Test-1 for Read-Write Operation/////
    
    class test1 extends base_test;
      `uvm_component_utils(test1)
      
      vseq_write_read seq1_h;
      
      function new(string name = "test1", uvm_component parent);
        super.new(name, parent);
      endfunction
      
      function void build_phase(uvm_phase phase);
        super.build_phase(phase);
      endfunction
      
      task run_phase (uvm_phase phase);
        phase.raise_objection(this);
        
        seq1_h = vseq_write_read::type_id::create("seq1_h");
        
        seq1_h.start(envh.v_sequencer);
        #50;
        phase.drop_objection(this);
        
      endtask
    endclass
      
      
    ///// Test-2 for Read-Only Operation/////
    
    class test2 extends base_test;
      `uvm_component_utils(test2)
      
      vseq_read_only seq2_h;
      
      function new(string name = "test1", uvm_component parent);
        super.new(name, parent);
      endfunction
      
      function void build_phase(uvm_phase phase);
        super.build_phase(phase);
      endfunction
      
      task run_phase (uvm_phase phase);
        phase.raise_objection(this);
        
        seq2_h = vseq_read_only::type_id::create("seq2_h");
        
        seq2_h.start(envh.v_sequencer);
        #50;
        phase.drop_objection(this);
        
      endtask
    endclass
      
      
    ///// Test-3 for Write-Only Operation/////
    
    class test3 extends base_test;
      `uvm_component_utils(test3)
      
      vseq_write_only seq3_h;
      
      function new(string name = "test3", uvm_component parent);
        super.new(name, parent);
      endfunction
      
      function void build_phase(uvm_phase phase);
        super.build_phase(phase);
      endfunction
      
      task run_phase (uvm_phase phase);
        phase.raise_objection(this);
        
        seq3_h = vseq_write_only::type_id::create("seq3_h");
        
        seq3_h.start(envh.v_sequencer);
        #50;
        phase.drop_objection(this);
        
      endtask
    endclass
      
      
    ///// Test-4 for Write In Read-Only Operation = PSLVERR/////
    
    class test4 extends base_test;
      `uvm_component_utils(test4)
      
      vseq_wr_in_rd_only seq4_h;
      
      function new(string name = "test4", uvm_component parent);
        super.new(name, parent);
      endfunction
      
      function void build_phase(uvm_phase phase);
        super.build_phase(phase);
      endfunction
      
      task run_phase (uvm_phase phase);
        phase.raise_objection(this);
        
        seq4_h = vseq_wr_in_rd_only::type_id::create("seq4_h");
        
        seq4_h.start(envh.v_sequencer);
        #50;
        phase.drop_objection(this);
        
      endtask
    endclass
      
      
    ///// Test-5 for Read From Write-Only Operation = PSLVERR/////
    
    class test5 extends base_test;
      `uvm_component_utils(test5)
      
       vseq_rd_fr_wr_only seq5_h;
      
      function new(string name = "test5", uvm_component parent);
        super.new(name, parent);
      endfunction
      
      function void build_phase(uvm_phase phase);
        super.build_phase(phase);
      endfunction
      
      task run_phase (uvm_phase phase);
        phase.raise_objection(this);
        
        seq5_h = vseq_rd_fr_wr_only::type_id::create("seq5_h");
        
        seq5_h.start(envh.v_sequencer);
        #50;
        phase.drop_objection(this);
        
      endtask
    endclass
      
    
    
    
    
    /*
    /////// START ALL TESTS////////
   
    
    class apb_base_test extends base_test;
      `uvm_component_utils(apb_base_test)
      //handles of all above v_seqs 
      
      vseq_write_read      vseq_wr;
      vseq_read_only       vseq_r_only;
      vseq_write_only      vseq_w_only;
      vseq_wr_in_rd_only   vseq_wrrd_only;
      vseq_rd_fr_wr_only   vseq_rdwr_only;
    
      function new(string name = "apb_base_test", uvm_component parent);
        super.new(name, parent);
      endfunction
      
      function void build_phase(uvm_phase phase);
        super.build_phase(phase);
      endfunction
      
      task run_phase(uvm_phase phase);
        super.run_phase(phase);
        vseq_wr = vseq_write_read::type_id::create("vseq_wr");
        vseq_r_only = vseq_read_only::type_id::create("vseq_r_only");
        vseq_w_only = vseq_write_only::type_id::create("vseq_w_only");
        vseq_wrrd_only = vseq_wr_in_rd_only::type_id::create("vseq_wrrd_only");
        vseq_rdwr_only = vseq_rd_fr_wr_only::type_id::create("vseq_rdwr_only");  
        
        phase.raise_objection(this);
        
         repeat(1)
            begin
              vseq_wr.start(envh.apb_agt[0].seqrh); 
              #50;
              vseq_r_only.start(envh.apb_agt[0].seqrh); 
              #50;
              vseq_w_only.start(envh.apb_agt[0].seqrh);
              #50;
              vseq_wrrd_only.start(envh.apb_agt[0].seqrh);
              #50;
              vseq_rdwr_only.start(envh.apb_agt[0].seqrh);
            end
        phase.drop_objection(this);
      endtask
    endclass
              
    
   */
    
    
    
    
    
    
    
    
    
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      

  