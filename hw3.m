% ASSUMING EACH STATION HAS QUEUE SIZE OF 1
M = 50;
monteCarloIterations = 1e6;
warmup = 1000;
slot_time = 2e-4; % 0.2 ms
G_arr = zeros(size(10));
S_arr = zeros(size(10));
D_arr = zeros(size(10));


for i = 1:11
    successful = 0;
    total_arrivals = 0;
    counted_slots = 0;
    slots_waited = 0;

    backoff = zeros(M,1); 
    has_packet = zeros(M,1);
    Wmin = 2;
    Wmax = 1024;
    W = Wmin * ones(M,1); % backoff window exponent

    lambda = i * 20;
    p_arrival = 1- exp(-lambda * slot_time);

    for t = 1:monteCarloIterations % looping over every slot
        arrivals = (rand(M,1) < p_arrival); % 50 x 1 vector
        new_packets = sum(arrivals);
        total_arrivals = total_arrivals + new_packets; % Can't increase G past ~1.2 if using transmitted only
        has_packet = has_packet | arrivals;
        transmit = (has_packet & (backoff == 0));
        k = sum(transmit);
    
        if k == 0
            if t > warmup
                counted_slots = counted_slots + 1;
            end
        
        elseif k == 1
            if t > warmup
                successful = successful + 1;
                counted_slots = counted_slots + 1;
                slots_waited = slots_waited + 1;
            end
    
            tx_idx = find(transmit);
            has_packet(tx_idx) = 0;
            W(tx_idx) = Wmin;
            backoff(tx_idx) = 0;
        
        else % collision
            collided_idx = find(transmit);
    
            for j = collided_idx'
                W(j) = min(2*W(j), Wmax);
                backoff(j) = randi([0, W(j)-1]);
            end
            if t > warmup
                counted_slots = counted_slots + 1;
                slots_waited = slots_waited + backoff(j);
            end
        end
    
        backoff(backoff > 0) = backoff(backoff > 0) - 1;
    end
    G = total_arrivals/counted_slots;
    G_arr(i) = G;
    S = successful/counted_slots;
    S_arr(i) = S;
    D = (slots_waited/counted_slots) * slot_time;
    D_arr(i) = D;
end

figure;
plot(G_arr, S_arr, '.', 'MarkerSize', 12);
xlabel('G');
ylabel('S');
title('Throughput vs. Load for slotted ALOHA with binary backoff exponential algorithm retransmissions');

figure;
plot(D_arr, S_arr, '.', 'MarkerSize', 12);
xlabel('D');
ylabel('S');
title('Throughput vs Delay in seconds for slotted ALOHA with binary backoff exponential algorithm retransmissions');
grid on;
