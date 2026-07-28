function rbsAssigned = wfq_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig)
    rbsAssigned = zeros(numUEs, 1);
    
    % Helper function for Weighted Fair Queuing
    function assign_wfq(pool, sliceType, baseWeight)
        indices = find(arrayfun(@(x) strcmp(x.Type, sliceType), ueConfig));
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
    assign_wfq(embbRBsPool, 'eMBB', 1.0);
    assign_wfq(urllcRBsPool, 'uRLLC', 3.0);
    assign_wfq(mmtcRBsPool, 'mMTC', 2.0);
end
