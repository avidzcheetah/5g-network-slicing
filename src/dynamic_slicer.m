function [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(ueConfig, slotDemand, totalRBs, instantaneousRB_Rate)
    % Initialize true RB demand for each slice
    embbDemandRBs = 0;
    urllcDemandRBs = 0;
    mmtcDemandRBs = 0;
    
    % Calculate how many RBs each slice actually needs
    for idx = 1:length(ueConfig)
        if instantaneousRB_Rate(idx) > 0
            requiredRBs = ceil(slotDemand(idx) / instantaneousRB_Rate(idx));
        else
            requiredRBs = 0;
        end
        
        if strcmp(ueConfig(idx).Type, 'eMBB')
            embbDemandRBs = embbDemandRBs + requiredRBs;
        elseif strcmp(ueConfig(idx).Type, 'uRLLC')
            urllcDemandRBs = urllcDemandRBs + requiredRBs;
        elseif strcmp(ueConfig(idx).Type, 'mMTC')
            mmtcDemandRBs = mmtcDemandRBs + requiredRBs;
        end
    end
    
    % STRICT QOS PRIORITY MANAGEMENT
    rbsRemaining = totalRBs;
    
    % Priority 1: uRLLC (Lowest Latency, Highest Priority)
    % uRLLC gets exactly what it needs, up to the total available system bandwidth.
    urllcRBsPool = min(urllcDemandRBs, rbsRemaining);
    rbsRemaining = rbsRemaining - urllcRBsPool;
    
    % Priority 2: mMTC (Thousands of Devices, Shares remainder)
    % mMTC takes what it needs from the remaining pool.
    mmtcRBsPool = min(mmtcDemandRBs, rbsRemaining);
    rbsRemaining = rbsRemaining - mmtcRBsPool;
    
    % Priority 3: eMBB (Highest Throughput, Best Effort)
    % eMBB acts as a sponge. It gets 100% of whatever is left. During congestion,
    % eMBB loses bandwidth to protect uRLLC and mMTC.
    embbRBsPool = rbsRemaining;
end
