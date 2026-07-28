function rbsAssigned = priority_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig)
    rbsAssigned = zeros(numUEs, 1);
    
    % Helper function for Strict Priority within a slice based on channel condition (highest rate gets priority)
    function assign_priority(pool, sliceType)
        indices = find(arrayfun(@(x) strcmp(x.Type, sliceType), ueConfig));
        if pool <= 0 || isempty(indices)
            return;
        end
        % Sort by instantaneousRB_Rate (descending)
        rates = instantaneousRB_Rate(indices);
        [~, sortedIdx] = sort(rates, 'descend');
        
        remainingPool = pool;
        for i = 1:length(sortedIdx)
            if remainingPool > 0
                % Greedy assignment: give up to what they "need" or fixed amount (say 5 RBs at a time)
                % For simplicity, we just give them everything they need up to remainingPool
                % Since we don't have slotDemand here, we'll give a fixed block (e.g. 10 RBs) 
                % or divide by a priority weight. 
                % A true strict priority would give max RBs to the best user.
                rbsToGive = min(remainingPool, 15); % Give up to 15 RBs per user
                rbsAssigned(indices(sortedIdx(i))) = rbsToGive;
                remainingPool = remainingPool - rbsToGive;
            else
                break;
            end
        end
    end

    assign_priority(embbRBsPool, 'eMBB');
    assign_priority(urllcRBsPool, 'uRLLC');
    assign_priority(mmtcRBsPool, 'mMTC');
end
