function [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(ueConfig, slotDemand, totalRBs, instantaneousRB_Rate, schedAlgo)
    % QoS-aware dynamic slicer with minimum slice guarantees
    if nargin < 5
        schedAlgo = 'Priority';
    end
    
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
    
    if strcmp(schedAlgo, 'Proportional Fair') || strcmp(schedAlgo, 'pf_scheduler')
        % Proportional Fair: Weighted sharing to prevent eMBB from entirely consuming the cell
        % Give URLLC and mMTC an artificially higher weight so they get meaningful PRB allocations
        w_embb = 1;
        w_urllc = 8;
        w_mmtc = 5;
        
        weighted_embb = embbDemandRBs * w_embb;
        weighted_urllc = urllcDemandRBs * w_urllc;
        weighted_mmtc = mmtcDemandRBs * w_mmtc;
        total_weight = weighted_embb + weighted_urllc + weighted_mmtc + 1e-6;
        
        embbRBsPool = floor(allocatableRBs * (weighted_embb / total_weight));
        urllcRBsPool = floor(allocatableRBs * (weighted_urllc / total_weight));
        mmtcRBsPool = allocatableRBs - embbRBsPool - urllcRBsPool;
    else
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
    end
    
    % Add guaranteed minimums back to each active slice
    if haseMBB;  embbRBsPool  = embbRBsPool  + minRBsPerSlice; end
    if hasuRLLC; urllcRBsPool = urllcRBsPool + minRBsPerSlice; end
    if hasmMTC;  mmtcRBsPool  = mmtcRBsPool  + minRBsPerSlice; end
end
