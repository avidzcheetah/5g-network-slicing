function rbsAssigned = pf_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, mmtcRBsPool, numUEs, ueConfig)
    % Calculate Proportional Fair priority metric for all users
    pfPriority = instantaneousRB_Rate ./ avgThroughput;
    rbsAssigned = zeros(numUEs, 1);

    % Find users by slice type
    embbIdx = []; urllcIdx = []; mmtcIdx = [];
    for i = 1:numUEs
        if strcmp(ueConfig(i).Type, 'eMBB')
            embbIdx = [embbIdx, i];
        elseif strcmp(ueConfig(i).Type, 'uRLLC')
            urllcIdx = [urllcIdx, i];
        elseif strcmp(ueConfig(i).Type, 'mMTC')
            mmtcIdx = [mmtcIdx, i];
        end
    end

    % Allocate eMBB RBs to the eMBB user with the highest priority
    if ~isempty(embbIdx)
        [~, localMaxId] = max(pfPriority(embbIdx));
        maxId = embbIdx(localMaxId);
        rbsAssigned(maxId) = embbRBsPool;
    end

    % Allocate uRLLC RBs to the uRLLC user with the highest priority
    if ~isempty(urllcIdx)
        [~, localMaxId] = max(pfPriority(urllcIdx));
        maxId = urllcIdx(localMaxId);
        rbsAssigned(maxId) = urllcRBsPool;
    end

    % Allocate mMTC RBs to the mMTC user with the highest priority
    if ~isempty(mmtcIdx)
        [~, localMaxId] = max(pfPriority(mmtcIdx));
        maxId = mmtcIdx(localMaxId);
        rbsAssigned(maxId) = mmtcRBsPool;
    end
end