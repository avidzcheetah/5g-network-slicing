function [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(ueConfig, slotDemand, totalRBs, instantaneousRB_Rate)
    % QoS-aware dynamic slicer with minimum slice guarantees
    
    embbDemandRBs  = 0;
    urllcDemandRBs = 0;
    mmtcDemandRBs  = 0;
    haseMBB = false; hasuRLLC = false; hasmMTC = false;
    
    for idx = 1:length(ueConfig)
        if instantaneousRB_Rate(idx) > 0
            requiredRBs = ceil(slotDemand(idx) / instantaneousRB_Rate(idx));
        else
            requiredRBs = 0;
        end
        
        if strcmp(ueConfig(idx).Type, 'eMBB')
            embbDemandRBs = embbDemandRBs + requiredRBs;
            haseMBB = true;
        elseif strcmp(ueConfig(idx).Type, 'uRLLC')
            urllcDemandRBs = urllcDemandRBs + requiredRBs;
            hasuRLLC = true;
        elseif strcmp(ueConfig(idx).Type, 'mMTC')
            mmtcDemandRBs = mmtcDemandRBs + requiredRBs;
            hasmMTC = true;
        end
    end
    
    % Minimum guaranteed RBs per active slice (prevents total starvation)
    minRBsPerSlice = 3;
    numActiveSlices = haseMBB + hasuRLLC + hasmMTC;
    reservedRBs = minRBsPerSlice * numActiveSlices;
    allocatableRBs = max(totalRBs - reservedRBs, 0);
    
    % STRICT QOS PRIORITY on the allocatable pool
    rbsRemaining = allocatableRBs;
    
    % Priority 1: uRLLC (Lowest Latency, Highest Priority)
    urllcRBsPool = min(urllcDemandRBs, rbsRemaining);
    rbsRemaining = rbsRemaining - urllcRBsPool;
    
    % Priority 2: mMTC (Thousands of Devices, Shares remainder)
    mmtcRBsPool = min(mmtcDemandRBs, rbsRemaining);
    rbsRemaining = rbsRemaining - mmtcRBsPool;
    
    % Priority 3: eMBB (Best Effort sponge — gets all leftovers)
    embbRBsPool = rbsRemaining;
    
    % Add guaranteed minimums back to each active slice
    if haseMBB;  embbRBsPool  = embbRBsPool  + minRBsPerSlice; end
    if hasuRLLC; urllcRBsPool = urllcRBsPool + minRBsPerSlice; end
    if hasmMTC;  mmtcRBsPool  = mmtcRBsPool  + minRBsPerSlice; end
end
