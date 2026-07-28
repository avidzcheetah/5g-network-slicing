function rbsAssigned = pf_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig, slotDemand)
    % Proportional Fair scheduler: distributes RBs proportionally to PF metric
    % PF metric = instantaneous_rate / average_throughput (favors starved users)
    
    pfPriority = instantaneousRB_Rate ./ (avgThroughput + 1e-6);
    rbsAssigned = zeros(numUEs, 1);

    % Group ACTIVE users by slice type
    activeIdx = find(slotDemand > 0);
    embbIdx  = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'eMBB'), activeIdx));
    urllcIdx = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'uRLLC'), activeIdx));
    mmtcIdx  = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'mMTC'), activeIdx));

    % Distribute RBs within each slice pool
    allocate_slice(embbIdx,  embbRBsPool);
    allocate_slice(urllcIdx, urllcRBsPool);
    allocate_slice(mmtcIdx,  mmtcRBsPool);

    function allocate_slice(indices, pool)
        if isempty(indices) || pool <= 0
            return;
        end
        priorities = pfPriority(indices);
        totalPri = sum(priorities);
        
        if totalPri == 0
            % Equal distribution fallback
            base = floor(pool / length(indices));
            rbsAssigned(indices) = base;
            leftover = pool - base * length(indices);
            for j = 1:leftover
                rbsAssigned(indices(j)) = rbsAssigned(indices(j)) + 1;
            end
        else
            % Proportional distribution based on PF metric
            shares = priorities / totalPri;
            for j = 1:length(indices)
                rbsAssigned(indices(j)) = floor(pool * shares(j));
            end
            % Distribute leftover RBs to highest-priority users
            assigned = sum(rbsAssigned(indices));
            leftover = real(round(pool - assigned));
            [~, sortIdx] = sort(shares, 'descend');
            for j = 1:leftover
                rbsAssigned(indices(sortIdx(j))) = rbsAssigned(indices(sortIdx(j))) + 1;
            end
        end
    end
end