function [embbRBsPool, urllcRBsPool, mmtcRBsPool] = dynamic_slicer(ueConfig, slotDemand, totalRBs)
    embbDemand = 0;
    urllcDemand = 0;
    mmtcDemand = 0;
    
    for idx = 1:length(ueConfig)
        if strcmp(ueConfig(idx).Type, 'eMBB')
            embbDemand = embbDemand + slotDemand(idx);
        elseif strcmp(ueConfig(idx).Type, 'uRLLC')
            urllcDemand = urllcDemand + slotDemand(idx);
        elseif strcmp(ueConfig(idx).Type, 'mMTC')
            mmtcDemand = mmtcDemand + slotDemand(idx);
        end
    end
    
    totalDemand = embbDemand + urllcDemand + mmtcDemand;
    
    if totalDemand > 0
        % Dynamic proportional allocation based on aggregate slice demand
        embbRatio = embbDemand / totalDemand;
        urllcRatio = urllcDemand / totalDemand;
        mmtcRatio = mmtcDemand / totalDemand;
        
        % Enforce minimum thresholds to prevent slice starvation (e.g. 5% each if present)
        % Only enforce minimum if there is actual demand for that slice type
        if embbDemand > 0; embbRatio = max(0.05, embbRatio); end
        if urllcDemand > 0; urllcRatio = max(0.05, urllcRatio); end
        if mmtcDemand > 0; mmtcRatio = max(0.05, mmtcRatio); end
        
        % Re-normalize after thresholding
        totalRatio = embbRatio + urllcRatio + mmtcRatio;
        embbRatio = embbRatio / totalRatio;
        urllcRatio = urllcRatio / totalRatio;
        mmtcRatio = mmtcRatio / totalRatio;
        
        embbRBsPool = floor(totalRBs * embbRatio);
        urllcRBsPool = floor(totalRBs * urllcRatio);
        % Give any rounding leftovers to mMTC or whoever
        mmtcRBsPool = totalRBs - (embbRBsPool + urllcRBsPool);
    else
        % Default fallback if there's no active demand
        embbRBsPool = floor(totalRBs * 0.50);
        urllcRBsPool = floor(totalRBs * 0.30);
        mmtcRBsPool = totalRBs - (embbRBsPool + urllcRBsPool);
    end
end
