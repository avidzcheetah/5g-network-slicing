function rbsAssigned = pf_scheduler(instantaneousRB_Rate, avgThroughput, embbRBsPool, urllcRBsPool, numUEs)
 
    pfPriority = instantaneousRB_Rate ./ avgThroughput;
    rbsAssigned = zeros(numUEs, 1);

    if pfPriority(1) >= pfPriority(2)
        rbsAssigned(1) = embbRBsPool;
    else
        rbsAssigned(2) = embbRBsPool;
    end

    if pfPriority(3) >= pfPriority(4)
        rbsAssigned(3) = urllcRBsPool;
    else
        rbsAssigned(4) = urllcRBsPool;
    end
end