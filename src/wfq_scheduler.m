function rbsAssigned = wfq_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig, slotDemand)
    rbsAssigned = zeros(numUEs, 1);
    
    % Group ACTIVE users by slice type
    activeIdx = find(slotDemand > 0);
    embbIdx  = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'eMBB'), activeIdx));
    urllcIdx = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'uRLLC'), activeIdx));
    mmtcIdx  = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'mMTC'), activeIdx));
    
    % Helper function for Weighted Fair Queuing
    function assign_wfq(pool, indices, baseWeight)
        if pool <= 0 || isempty(indices)
            return;
        end
        % Calculate dynamic weights (e.g., baseWeight * (1 / (avgThroughput + epsilon)))
        weights = zeros(length(indices), 1);
        for i = 1:length(indices)
            % Inverse of throughput acts as the queue weight (users with less historical throughput get higher weight)
            weights(i) = baseWeight / (avgThroughput(indices(i)) + 1e-3);
        end
        
        % Normalize weights
        totalWeight = sum(weights);
        if totalWeight == 0
            weights = ones(length(indices), 1) / length(indices);
        else
            weights = weights / totalWeight;
        end
        
        % Distribute proportional to weight
        for i = 1:length(indices)
            rbsAssigned(indices(i)) = floor(pool * weights(i));
        end
        
        % Distribute leftover from floor
        assigned = sum(rbsAssigned(indices));
        remainder = pool - assigned;
        [~, sortedIdx] = sort(weights, 'descend');
        for i = 1:remainder
            if i <= length(sortedIdx)
                rbsAssigned(indices(sortedIdx(i))) = rbsAssigned(indices(sortedIdx(i))) + 1;
            end
        end
    end

    % Base weights
    assign_wfq(embbRBsPool, embbIdx, 2);
    assign_wfq(urllcRBsPool, urllcIdx, 5);
    assign_wfq(mmtcRBsPool, mmtcIdx, 1);
end
