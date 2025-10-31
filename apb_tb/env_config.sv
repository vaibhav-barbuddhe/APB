
class env_config extends uvm_object;
  `uvm_object_utils(env_config)
  
  bit has_functional_coverage = 1;
  bit has_scoreboard = 1;
  bit has_apb_agent = 1;
  bit has_virtual_sequencer = 1;
  bit has_no_of_apb_agents = 1;
  
  apb_config m_apb_cfg[];
  
  int no_of_duts = 1;
  int no_of_apb_agents = 1 ;
  int no_of_apb_config = 1;
  
  
  extern function new(string name = "env_config");
  
endclass

function env_config::new(string name = "env_config");
  super.new(name);
endfunction