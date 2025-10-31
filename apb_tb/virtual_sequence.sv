

class virtual_sequence extends uvm_sequence #(uvm_sequence_item);
  `uvm_object_utils(virtual_sequence)
  
  apb_sequencer apb_seqrh[];
  virtual_sequencer v_sequencer;
  env_config e_cfg;
  
          read_write_op rw; //declare handle for the sequence which is written in apb_seqs
          read_only_op ro; //declare handle for the sequence which is written in apb_seqs
                  
        write_only_op wo; //declare handle for the sequence which is written in apb_seqs
        write_in_read wir; //declare handle for the sequence which is written in apb_seqs
                read_from_write rfw; //declare handle for the sequence which is written in apb_seqs
  
   
          
        
  

  extern function new(string name = "virtual_sequence");
    extern task body();
    
    endclass
    
    function virtual_sequence::new(string name = "virtual_sequence");
      super.new(name);
    endfunction
    
    
    task virtual_sequence::body();
        
        if(!uvm_config_db #(env_config)::get(null, get_full_name(), "env_config", e_cfg))
          `uvm_fatal("VIRTUAL SEQUENCE", "Cannot get config data in virtual sequence")
          
          apb_seqrh = new[e_cfg.no_of_apb_agents];
        
        assert($cast(v_sequencer,m_sequencer))
          
          else
            begin
              `uvm_error("BODY","Casting Failed")
            end
        
        foreach(apb_seqrh[i])
          apb_seqrh[i] = v_sequencer.apb_seqrh[i]; //assign apb_seqr from virtual seqr to the physical apb sequencer
        
      endtask
          
          
          
      
      
     ////// Seq1 For Write and Read Operation////
      
      class vseq_write_read extends virtual_sequence;
        `uvm_object_utils(vseq_write_read)
        
        read_write_op rw; //declare handle for the sequence which is written in apb_seqs
        
        function new(string name = "vseq_write_read");
          super.new(name);
        endfunction
        
        task body();
          `uvm_info("VIRTUAL SEQUENCE", "WRITE_READ SEQ", UVM_LOW)
          super.body();
          
          rw = read_write_op::type_id::create("rw");
          
          foreach(apb_seqrh[i])
            rw.start(apb_seqrh[i]); //starting virtual sequence onto the sequencer handle of apb_sequencer
        endtask
      endclass
          
         
      //////Seq2 For Read-Only Operation/////////////
      
      class vseq_read_only extends virtual_sequence;
        `uvm_object_utils(vseq_read_only)
        
        read_only_op ro; //declare handle for the sequence which is written in apb_seqs
        
        function new(string name = "vseq_read_only");
          super.new(name);
        endfunction
        
        task body();
          `uvm_info("VIRTUAL SEQUENCE", "READ-ONLY SEQ", UVM_LOW)
          super.body();
          
          ro = read_only_op::type_id::create("ro");
          
          foreach(apb_seqrh[i])
            ro.start(apb_seqrh[i]); //starting virtual sequence onto the sequencer handle of apb_sequencer
        endtask
      endclass
          
      
            //////Seq3 For Write-Only Operation/////////////
      
      
      class vseq_write_only extends virtual_sequence;
        `uvm_object_utils(vseq_write_only)
        
        write_only_op wo; //declare handle for the sequence which is written in apb_seqs
        
        function new(string name = "vseq_write_only");
          super.new(name);
        endfunction
        
        task body();
          `uvm_info("VIRTUAL SEQUENCE", "WRITE-ONLY SEQ", UVM_LOW)
          super.body();
          
          wo = write_only_op::type_id::create("wo");
          
          foreach(apb_seqrh[i])
            wo.start(apb_seqrh[i]); //starting virtual sequence onto the sequencer handle of apb_sequencer
        endtask
      endclass
      
      
          
      /////Seq4 writing into read-only register ,will get PSLVERR/////
      
      class vseq_wr_in_rd_only extends virtual_sequence;
        `uvm_object_utils(vseq_wr_in_rd_only)
        
        write_in_read wir; //declare handle for the sequence which is written in apb_seqs
        
        function new(string name = "vseq_wr_in_rd_only");
          super.new(name);
        endfunction
        
        task body();
          `uvm_info("VIRTUAL SEQUENCE", "WRITE-IN-READ SEQ", UVM_LOW)
          super.body();
          
          wir = write_in_read::type_id::create("wir");
          
          foreach(apb_seqrh[i])
            wir.start(apb_seqrh[i]); //starting virtual sequence onto the sequencer handle of apb_sequencer
        endtask
      endclass
      
      
      
      
      /////Seq5 reading from write-only register ,will get PSLVERR/////
      
      class vseq_rd_fr_wr_only extends virtual_sequence;
        `uvm_object_utils(vseq_rd_fr_wr_only)
        
        read_from_write rfw; //declare handle for the sequence which is written in apb_seqs
        
        function new(string name = "vseq_rd_fr_wr_only");
          super.new(name);
        endfunction
        
        task body();
          `uvm_info("VIRTUAL SEQUENCE", "READ-FROM-WRITE SEQ", UVM_LOW)
          super.body();
          
          rfw = read_from_write::type_id::create("rfw");
          
          foreach(apb_seqrh[i])
            rfw.start(apb_seqrh[i]); //starting virtual sequence onto the sequencer handle of apb_sequencer
        endtask
      endclass
      
      /////////
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
      
          
          
          
          
          
          
          
          
          