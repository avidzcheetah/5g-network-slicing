function rbsAssigned = priority_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig, slotDemand)
    rbsAssigned = zeros(numUEs, 1);
    
    % Group ACTIVE users by slice type
    activeIdx = find(slotDemand > 0);
    embbIdx  = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'eMBB'), activeIdx));
    urllcIdx = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'uRLLC'), activeIdx));
    mmtcIdx  = activeIdx(arrayfun(@(x) strcmp(ueConfig(x).Type, 'mMTC'), activeIdx));
    
    % Helper function for Strict Priority within a slice based on channel condition (highest rate gets priority)
    function assign_priority(pool, indices)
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

    assign_priority(embbRBsPool, embbIdx);
    assign_priority(urllcRBsPool, urllcIdx);
    assign_priority(mmtcRBsPool, mmtcIdx);
end
