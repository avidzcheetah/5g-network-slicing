function rbsAssigned = rr_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig, slotDemand)
    rbsAssigned = zeros(numUEs, 1);
    
    % Group ACTIVE users by slice type
    activeIdx = find(slotDemand > 0);
    embbIdx  = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'eMBB'), activeIdx));
    urllcIdx = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'uRLLC'), activeIdx));
    mmtcIdx  = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'mMTC'), activeIdx));
    
    % Helper function for Round Robin within a slice
    function assign_rr(pool, indices)
        if pool <= 0 || isempty(indices)
            return;
        end
        n = length(indices);
        % Base equal distribution
        base = floor(pool / n);
        remainder = mod(pool, n);
        rbsAssigned(indices) = base;
        % Distribute remainder to the first few
        for i = 1:remainder
            rbsAssigned(indices(i)) = rbsAssigned(indices(i)) + 1;
        end
    end

    assign_rr(embbRBsPool, embbIdx);
    assign_rr(urllcRBsPool, urllcIdx);
    assign_rr(mmtcRBsPool, mmtcIdx);
end
