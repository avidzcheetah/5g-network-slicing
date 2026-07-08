function [instantaneousRB_Rate, slotDemand] = channel_model(ueConfig, numUEs, gnobPosition, carrier, slotDuration)
    
    instantaneousRB_Rate = zeros(numUEs, 1);
    slotDemand           = zeros(numUEs, 1);
    
    for idx = 1:numUEs
        distance = norm(ueConfig(idx).Position - gnobPosition);
        pathLoss = 20 * log10(distance) + 38.4 + (randn * 2.5); 
        snrLinear = 10^((35 - pathLoss) / 10);
        rbBandwidth = 12 * (carrier.SubcarrierSpacing * 1e3); 
        instantaneousRB_Rate(idx) = rbBandwidth * log2(1 + snrLinear) * slotDuration;
        slotDemand(idx) = ueConfig(idx).TrafficLoad * slotDuration;
    end
end