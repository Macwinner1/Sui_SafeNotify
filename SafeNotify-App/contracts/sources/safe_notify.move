#[allow(duplicate_alias, unused_field, lint(public_entry))]
module safe_notify::safe_notify {
    use sui::object::{UID, ID};
    use sui::tx_context::TxContext;
    use sui::table::{Self, Table};
    use sui::dynamic_field;
    use sui::event;
    use sui::clock::{Self, Clock};
    use std::string::{Self, String};

    // ========== Error Codes ==========
    const E_INVALID_RATING: u64 = 1;
    const E_ALREADY_SUBMITTED_FEEDBACK: u64 = 2;
    const E_ALREADY_VOTED: u64 = 3;
    const E_UNAUTHORIZED: u64 = 4;
    const E_TOKEN_NOT_FOUND: u64 = 5;
    const E_FEEDBACK_NOT_FOUND: u64 = 6;
    const E_INVALID_SCORE: u64 = 7;

    // ========== Constants ==========
    const MIN_RATING: u8 = 1;
    const MAX_RATING: u8 = 5;
    const MIN_RISK_SCORE: u8 = 0;
    const MAX_RISK_SCORE: u8 = 100;

    // ========== Core Data Structures ==========

    /// TokenInfo: Stores basic token information and metadata
    public struct TokenInfo has key, store {
        id: UID,
        token_id: ID,
        name: String,
        symbol: String,
        description: String,
        is_suspicious: bool,
        created_at: u64,
        updated_at: u64,
    }

    /// Reputation: Stores user-submitted feedback for a token
    public struct Reputation has key, store {
        id: UID,
        token_id: ID,
        user_address: address,
        rating: u8,
        comment: String,
        flags: vector<String>,
        upvotes: u64,
        downvotes: u64,
        created_at: u64,
        is_visible: bool,
    }

    /// RiskScore: Stores AI-generated risk assessment
    public struct RiskScore has key, store {
        id: UID,
        token_id: ID,
        score: u8,
        confidence: u8,
        source: String,
        created_at: u64,
        metadata: String,
    }

    /// UserReputation: Tracks user credibility and contribution quality
    public struct UserReputation has key, store {
        id: UID,
        user_address: address,
        total_feedbacks: u64,
        total_votes_cast: u64,
        total_upvotes_received: u64,
        total_downvotes_received: u64,
        reputation_score: u64,
        is_verified: bool,
        joined_at: u64,
        last_activity: u64,
    }

    /// FeedbackVote: Tracks votes on reputation entries
    public struct FeedbackVote has key, store {
        id: UID,
        feedback_id: ID,
        voter_address: address,
        is_upvote: bool,
        created_at: u64,
    }

    /// TokenFlag: Records flagging events and appeals
    public struct TokenFlag has key, store {
        id: UID,
        token_id: ID,
        flagger_address: address,
        flag_type: String,
        reason: String,
        is_appealed: bool,
        appeal_reason: String,
        created_at: u64,
        resolved_at: Option<u64>,
    }

    /// OnChainMetrics: Stores behavioral analysis data
    public struct OnChainMetrics has key, store {
        id: UID,
        token_id: ID,
        transfer_volume: u64,
        holder_count: u64,
        contract_calls: u64,
        liquidity_changes: vector<u64>,
        price_volatility: u64,
        last_updated: u64,
    }

    // ========== Main Registry Structure ==========

    /// SafeNotifyRegistry: Main storage structure for the entire system
    public struct SafeNotifyRegistry has key {
        id: UID,
        // Core storage tables
        tokens: Table<ID, TokenInfo>,
        feedback_by_token: Table<ID, vector<ID>>,
        feedback_by_id: Table<ID, Reputation>,
        risk_scores: Table<ID, RiskScore>,
        user_reputations: Table<address, UserReputation>,
        feedback_votes: Table<ID, vector<ID>>,
        token_flags: Table<ID, vector<ID>>,
        on_chain_metrics: Table<ID, OnChainMetrics>,
        
        // Access control
        oracle_address: address,
        admin_address: address,
        
        // System metrics
        total_tokens: u64,
        total_feedback: u64,
        total_users: u64,
        created_at: u64,
    }

    // ========== Events ==========

    public struct FeedbackSubmitted has copy, drop {
        token_id: ID,
        user_address: address,
        feedback_id: ID,
        rating: u8,
        timestamp: u64,
    }

    public struct FeedbackVoted has copy, drop {
        feedback_id: ID,
        voter_address: address,
        is_upvote: bool,
        timestamp: u64,
    }

    public struct RiskScoreUpdated has copy, drop {
        token_id: ID,
        score: u8,
        source: String,
        timestamp: u64,
    }

    public struct TokenFlagged has copy, drop {
        token_id: ID,
        flagger_address: address,
        flag_type: String,
        timestamp: u64,
    }

    public struct FlagAppealed has copy, drop {
        token_id: ID,
        appellant_address: address,
        appeal_reason: String,
        timestamp: u64,
    }

    public struct TokenStatusChanged has copy, drop {
        token_id: ID,
        timestamp: u64,
    }

    // ========== Initialization ==========

    /// Initialize the SafeNotify registry
    fun init(ctx: &mut TxContext) {
        let registry = SafeNotifyRegistry {
            id: object::new(ctx),
            tokens: table::new(ctx),
            feedback_by_token: table::new(ctx),
            feedback_by_id: table::new(ctx),
            risk_scores: table::new(ctx),
            user_reputations: table::new(ctx),
            feedback_votes: table::new(ctx),
            token_flags: table::new(ctx),
            on_chain_metrics: table::new(ctx),
            oracle_address: tx_context::sender(ctx),
            admin_address: tx_context::sender(ctx),
            total_tokens: 0,
            total_feedback: 0,
            total_users: 0,
            created_at: 0, // Will be set when first used with Clock
        };
        
        sui::transfer::share_object(registry);
    }

    // ========== Helper Functions ==========

    /// Validate rating input
    fun validate_rating(rating: u8) {
        assert!(rating >= MIN_RATING && rating <= MAX_RATING, E_INVALID_RATING);
    }

    /// Validate risk score input
    fun validate_risk_score(score: u8) {
        assert!(score >= MIN_RISK_SCORE && score <= MAX_RISK_SCORE, E_INVALID_SCORE);
    }

    /// Check if user has already submitted feedback for a token
    fun has_user_feedback(registry: &SafeNotifyRegistry, token_id: ID, user_address: address): bool {
        if (!table::contains(&registry.feedback_by_token, token_id)) {
            return false
        };
        
        let feedback_ids = table::borrow(&registry.feedback_by_token, token_id);
        let mut i = 0;
        let len = vector::length(feedback_ids);
        
        while (i < len) {
            let feedback_id = *vector::borrow(feedback_ids, i);
            if (table::contains(&registry.feedback_by_id, feedback_id)) {
                let feedback = table::borrow(&registry.feedback_by_id, feedback_id);
                if (feedback.user_address == user_address) {
                    return true
                };
            };
            i = i + 1;
        };
        
        false
    }

    /// Check if user has already voted on feedback
    fun has_user_voted(registry: &SafeNotifyRegistry, feedback_id: ID, user_address: address): bool {
        if (!table::contains(&registry.feedback_votes, feedback_id)) {
            return false
        };
        
        let vote_ids = table::borrow(&registry.feedback_votes, feedback_id);
        let mut i = 0;
        let len = vector::length(vote_ids);
        
        while (i < len) {
            let vote_id = *vector::borrow(vote_ids, i);
            if (dynamic_field::exists_(&registry.id, vote_id)) {
                let vote: &FeedbackVote = dynamic_field::borrow(&registry.id, vote_id);
                if (vote.voter_address == user_address) {
                    return true
                };
            };
            i = i + 1;
        };
        
        false
    }

    /// Get or create user reputation
    fun get_or_create_user_reputation(
        registry: &mut SafeNotifyRegistry, 
        user_address: address,
        timestamp: u64,
        ctx: &mut TxContext
    ): &mut UserReputation {
        if (!table::contains(&registry.user_reputations, user_address)) {
            let user_rep = UserReputation {
                id: object::new(ctx),
                user_address,
                total_feedbacks: 0,
                total_votes_cast: 0,
                total_upvotes_received: 0,
                total_downvotes_received: 0,
                reputation_score: 100, // Start with neutral score
                is_verified: false,
                joined_at: timestamp,
                last_activity: timestamp,
            };
            table::add(&mut registry.user_reputations, user_address, user_rep);
            registry.total_users = registry.total_users + 1;
        };
        
        table::borrow_mut(&mut registry.user_reputations, user_address)
    }

    /// Calculate weighted reputation score based on user feedback quality
    fun calculate_reputation_score(user_rep: &UserReputation): u64 {
        if (user_rep.total_feedbacks == 0) {
            return 100 // Neutral starting score
        };
        
        let positive_ratio = if (user_rep.total_upvotes_received + user_rep.total_downvotes_received == 0) {
            50
        } else {
            (user_rep.total_upvotes_received * 100) / (user_rep.total_upvotes_received + user_rep.total_downvotes_received)
        };
        
        // Base score influenced by feedback quality and activity
        let base_score = (positive_ratio * 70) / 100 + 30;
        
        // Bonus for verified users
        if (user_rep.is_verified) {
            base_score + 20
        } else {
            base_score
        }
    }

    // ========== Entry Functions ==========

    /// Submit feedback for a token
    public fun submit_feedback(
        registry: &mut SafeNotifyRegistry,
        token_id: ID,
        rating: u8,
        comment: vector<u8>,
        flags: vector<vector<u8>>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        validate_rating(rating);
        let user_address = tx_context::sender(ctx);
        
        // Check if user has already submitted feedback for this token
        assert!(!has_user_feedback(registry, token_id, user_address), E_ALREADY_SUBMITTED_FEEDBACK);
        
        let timestamp = clock::timestamp_ms(clock);
        
        // Create or get token info
        if (!table::contains(&registry.tokens, token_id)) {
            let token_info = TokenInfo {
                id: object::new(ctx),
                token_id,
                name: string::utf8(b"Unknown Token"),
                symbol: string::utf8(b"UNK"),
                description: string::utf8(b"Token added via feedback"),
                is_suspicious: false,
                created_at: timestamp,
                updated_at: timestamp,
            };
            table::add(&mut registry.tokens, token_id, token_info);
            registry.total_tokens = registry.total_tokens + 1;
        };
        
        // Convert flag vectors to strings
        let mut flag_strings = vector::empty<String>();
        let mut i = 0;
        let flag_count = vector::length(&flags);
        while (i < flag_count) {
            let flag_bytes = vector::borrow(&flags, i);
            vector::push_back(&mut flag_strings, string::utf8(*flag_bytes));
            i = i + 1;
        };
        
        // Create feedback entry
        let feedback = Reputation {
            id: object::new(ctx),
            token_id,
            user_address,
            rating,
            comment: string::utf8(comment),
            flags: flag_strings,
            upvotes: 0,
            downvotes: 0,
            created_at: timestamp,
            is_visible: true,
        };
        
        let feedback_id = object::uid_to_inner(&feedback.id);
        table::add(&mut registry.feedback_by_id, feedback_id, feedback);
        
        // Update feedback index by token
        if (!table::contains(&registry.feedback_by_token, token_id)) {
            table::add(&mut registry.feedback_by_token, token_id, vector::empty<ID>());
        };
        let feedback_list = table::borrow_mut(&mut registry.feedback_by_token, token_id);
        vector::push_back(feedback_list, feedback_id);
        
        // Update user reputation
        let user_rep = get_or_create_user_reputation(registry, user_address, timestamp, ctx);
        user_rep.total_feedbacks = user_rep.total_feedbacks + 1;
        user_rep.last_activity = timestamp;
        user_rep.reputation_score = calculate_reputation_score(user_rep);
        
        registry.total_feedback = registry.total_feedback + 1;
        
        // Emit event
        event::emit(FeedbackSubmitted {
            token_id,
            user_address,
            feedback_id,
            rating,
            timestamp,
        });
    }

    /// Vote on feedback (upvote or downvote)
    public fun vote_feedback(
        registry: &mut SafeNotifyRegistry,
        feedback_id: ID,
        upvote: bool,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let user_address = tx_context::sender(ctx);
        
        // Check if feedback exists
        assert!(table::contains(&registry.feedback_by_id, feedback_id), E_FEEDBACK_NOT_FOUND);
        
        // Check if user has already voted on this feedback
        assert!(!has_user_voted(registry, feedback_id, user_address), E_ALREADY_VOTED);
        
        let timestamp = clock::timestamp_ms(clock);
        
        // Create vote record
        let vote = FeedbackVote {
            id: object::new(ctx),
            feedback_id,
            voter_address: user_address,
            is_upvote: upvote,
            created_at: timestamp,
        };
        
        let vote_id = object::uid_to_inner(&vote.id);
        dynamic_field::add(&mut registry.id, vote_id, vote);
        
        // Update vote index
        if (!table::contains(&registry.feedback_votes, feedback_id)) {
            table::add(&mut registry.feedback_votes, feedback_id, vector::empty<ID>());
        };
        let vote_list = table::borrow_mut(&mut registry.feedback_votes, feedback_id);
        vector::push_back(vote_list, vote_id);
        
        // Update feedback vote counts
        let feedback = table::borrow_mut(&mut registry.feedback_by_id, feedback_id);
        if (upvote) {
            feedback.upvotes = feedback.upvotes + 1;
        } else {
            feedback.downvotes = feedback.downvotes + 1;
        };
        
        // Update feedback author's reputation
        if (table::contains(&registry.user_reputations, feedback.user_address)) {
            let author_rep = table::borrow_mut(&mut registry.user_reputations, feedback.user_address);
            if (upvote) {
                author_rep.total_upvotes_received = author_rep.total_upvotes_received + 1;
            } else {
                author_rep.total_downvotes_received = author_rep.total_downvotes_received + 1;
            };
            author_rep.reputation_score = calculate_reputation_score(author_rep);
        };
        
        // Update voter's reputation
        let voter_rep = get_or_create_user_reputation(registry, user_address, timestamp, ctx);
        voter_rep.total_votes_cast = voter_rep.total_votes_cast + 1;
        voter_rep.last_activity = timestamp;
        
        // Emit event
        event::emit(FeedbackVoted {
            feedback_id,
            voter_address: user_address,
            is_upvote: upvote,
            timestamp,
        });
    }

    /// Submit AI-generated risk score (oracle only)
    public fun submit_risk_score(
        registry: &mut SafeNotifyRegistry,
        token_id: ID,
        score: u8,
        confidence: u8,
        source: vector<u8>,
        metadata: vector<u8>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        assert!(sender == registry.oracle_address, E_UNAUTHORIZED);
        
        validate_risk_score(score);
        validate_risk_score(confidence);
        
        let timestamp = clock::timestamp_ms(clock);
        
        let risk_score = RiskScore {
            id: object::new(ctx),
            token_id,
            score,
            confidence,
            source: string::utf8(source),
            created_at: timestamp,
            metadata: string::utf8(metadata),
        };
        
        table::add(&mut registry.risk_scores, token_id, risk_score);
        
        // Update token suspicious status based on risk score
        if (table::contains(&registry.tokens, token_id)) {
            let token_info = table::borrow_mut(&mut registry.tokens, token_id);
            token_info.is_suspicious = score > 70; // High risk threshold
            token_info.updated_at = timestamp;
        };
        
        // Emit event
        event::emit(RiskScoreUpdated {
            token_id,
            score,
            source: string::utf8(source),
            timestamp,
        });
    }

    /// Flag a token as suspicious
    public fun flag_token(
        registry: &mut SafeNotifyRegistry,
        token_id: ID,
        flag_type: vector<u8>,
        reason: vector<u8>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let user_address = tx_context::sender(ctx);
        let timestamp = clock::timestamp_ms(clock);
        
        // Check if token exists
        assert!(table::contains(&registry.tokens, token_id), E_TOKEN_NOT_FOUND);
        
        let flag = TokenFlag {
            id: object::new(ctx),
            token_id,
            flagger_address: user_address,
            flag_type: string::utf8(flag_type),
            reason: string::utf8(reason),
            is_appealed: false,
            appeal_reason: string::utf8(b""),
            created_at: timestamp,
            resolved_at: std::option::none(),
        };
        
        let flag_id = object::uid_to_inner(&flag.id);
        dynamic_field::add(&mut registry.id, flag_id, flag);
        
        // Update flag index
        if (!table::contains(&registry.token_flags, token_id)) {
            table::add(&mut registry.token_flags, token_id, vector::empty<ID>());
        };
        let flag_list = table::borrow_mut(&mut registry.token_flags, token_id);
        vector::push_back(flag_list, flag_id);
        
        // Update token status
        let token_info = table::borrow_mut(&mut registry.tokens, token_id);
        token_info.is_suspicious = true;
        token_info.updated_at = timestamp;
        
        // Emit event
        event::emit(TokenFlagged {
            token_id,
            flagger_address: user_address,
            flag_type: string::utf8(flag_type),
            timestamp,
        });
    }

    /// Appeal a token flag
    public fun appeal_flag(
        registry: &mut SafeNotifyRegistry,
        token_id: ID,
        appeal_reason: vector<u8>,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let user_address = tx_context::sender(ctx);
        let timestamp = clock::timestamp_ms(clock);
        
        // Check if token exists and is flagged
        assert!(table::contains(&registry.tokens, token_id), E_TOKEN_NOT_FOUND);
        assert!(table::contains(&registry.token_flags, token_id), E_TOKEN_NOT_FOUND);
        
        // Find the most recent flag and update it
        let flag_list = table::borrow(&registry.token_flags, token_id);
        if (vector::length(flag_list) > 0) {
            let latest_flag_id = *vector::borrow(flag_list, vector::length(flag_list) - 1);
            if (dynamic_field::exists_(&registry.id, latest_flag_id)) {
                let flag: &mut TokenFlag = dynamic_field::borrow_mut(&mut registry.id, latest_flag_id);
                flag.is_appealed = true;
                flag.appeal_reason = string::utf8(appeal_reason);
            };
        };
        
        // Emit event
        event::emit(FlagAppealed {
            token_id,
            appellant_address: user_address,
            appeal_reason: string::utf8(appeal_reason),
            timestamp,
        });
    }

    // ========== View Functions ==========

    /// Get comprehensive token status
    public fun get_token_status(registry: &SafeNotifyRegistry, token_id: ID): (bool, u8, u64, u64, u64) {
        let mut is_suspicious = false;
        let mut risk_score = 0;
        let mut total_feedback = 0;
        let mut avg_rating = 0;
        let mut flag_count = 0;
        
        // Check if token exists
        if (table::contains(&registry.tokens, token_id)) {
            let token_info = table::borrow(&registry.tokens, token_id);
            is_suspicious = token_info.is_suspicious;
        };
        
        // Get risk score
        if (table::contains(&registry.risk_scores, token_id)) {
            let risk = table::borrow(&registry.risk_scores, token_id);
            risk_score = risk.score;
        };
        
        // Calculate feedback metrics
        if (table::contains(&registry.feedback_by_token, token_id)) {
            let feedback_ids = table::borrow(&registry.feedback_by_token, token_id);
            total_feedback = vector::length(feedback_ids);
            
            if (total_feedback > 0) {
                let mut total_rating = 0;
                let mut i = 0;
                while (i < total_feedback) {
                    let feedback_id = *vector::borrow(feedback_ids, i);
                    if (table::contains(&registry.feedback_by_id, feedback_id)) {
                        let feedback = table::borrow(&registry.feedback_by_id, feedback_id);
                        total_rating = total_rating + (feedback.rating as u64);
                    };
                    i = i + 1;
                };
                avg_rating = total_rating / total_feedback;
            };
        };
        
        // Count flags
        if (table::contains(&registry.token_flags, token_id)) {
            let flags = table::borrow(&registry.token_flags, token_id);
            flag_count = vector::length(flags);
        };
        
        (is_suspicious, risk_score, total_feedback, avg_rating, flag_count)
    }

    /// Get user reputation details
    public fun get_user_reputation(registry: &SafeNotifyRegistry, user_address: address): (u64, u64, u64, u64, u64, bool) {
        if (table::contains(&registry.user_reputations, user_address)) {
            let user_rep = table::borrow(&registry.user_reputations, user_address);
            (
                user_rep.total_feedbacks,
                user_rep.total_votes_cast,
                user_rep.total_upvotes_received,
                user_rep.total_downvotes_received,
                user_rep.reputation_score,
                user_rep.is_verified
            )
        } else {
            (0, 0, 0, 0, 100, false)
        }
    }

    /// Update on-chain metrics for behavioral analysis
    public fun update_on_chain_metrics(
        registry: &mut SafeNotifyRegistry,
        token_id: ID,
        transfer_volume: u64,
        holder_count: u64,
        contract_calls: u64,
        price_volatility: u64,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        assert!(sender == registry.oracle_address, E_UNAUTHORIZED);
        
        let timestamp = clock::timestamp_ms(clock);
        
        if (table::contains(&registry.on_chain_metrics, token_id)) {
            let metrics = table::borrow_mut(&mut registry.on_chain_metrics, token_id);
            metrics.transfer_volume = transfer_volume;
            metrics.holder_count = holder_count;
            metrics.contract_calls = contract_calls;
            metrics.price_volatility = price_volatility;
            metrics.last_updated = timestamp;
        } else {
            let metrics = OnChainMetrics {
                id: object::new(ctx),
                token_id,
                transfer_volume,
                holder_count,
                contract_calls,
                liquidity_changes: vector::empty<u64>(),
                price_volatility,
                last_updated: timestamp,
            };
            table::add(&mut registry.on_chain_metrics, token_id, metrics);
        };
    }

    /// Admin function to set oracle address
    public fun set_oracle_address(
        registry: &mut SafeNotifyRegistry,
        new_oracle: address,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        assert!(sender == registry.admin_address, E_UNAUTHORIZED);
        registry.oracle_address = new_oracle;
    }

    /// Admin function to verify users
    public fun verify_user(
        registry: &mut SafeNotifyRegistry,
        user_address: address,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let sender = tx_context::sender(ctx);
        assert!(sender == registry.admin_address, E_UNAUTHORIZED);
        
        let timestamp = clock::timestamp_ms(clock);
        let user_rep = get_or_create_user_reputation(registry, user_address, timestamp, ctx);
        user_rep.is_verified = true;
        user_rep.reputation_score = calculate_reputation_score(user_rep);
    }
}