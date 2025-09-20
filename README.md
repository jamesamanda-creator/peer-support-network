Peer Support Network
A decentralized platform connecting individuals seeking mental health support with trained peer supporters through smart contracts on Stacks blockchain.
Overview
This contract facilitates anonymous connections between support seekers and peer supporters, featuring a reputation system, matching mechanisms, and fee-based request processing to ensure quality connections.
Features

Peer Supporter Registration: Supporters register with specialties and experience
Support Request System: Users can create support requests with matching fees
Intelligent Matching: Manual matching system with supporter verification
Reputation System: 5-star rating system with aggregate scores
Privacy Protection: Sensitive data stored as cryptographic hashes
Economic Incentives: Fee structure encourages quality participation

Contract Functions
Registration Functions

register-supporter(specialties, experience-years) - Register as peer supporter
update-supporter-status(active) - Toggle supporter availability

Support Request Functions

create-support-request(support-type, experience-level, availability-hash) - Create support request with fee
match-supporter(request-id, supporter) - Match requester with supporter

Rating Functions

rate-supporter(supporter, rating, feedback-hash) - Rate supporter (1-5 stars)

Administrative Functions

set-matching-fee(new-fee) - Update matching fee (owner only)

Read-only Functions

get-support-request(request-id) - Retrieve request details
get-supporter-profile(supporter) - Get supporter information
get-supporter-rating(supporter) - Calculate average supporter rating
get-match-details(match-id) - Retrieve match information
get-matching-fee() - Get current matching fee

Usage Flow

Peer supporters register with specialties and experience
Users create support requests (pays matching fee)
Users browse available supporters and create matches
After support sessions, users rate supporters
Reputation scores help future matching decisions

Deployment

Install Clarinet CLI
Clone this repository
Run clarinet check to validate contract
Deploy using clarinet deploy

Economic Model

Matching fees prevent spam requests
Reputation system ensures quality
Anonymous connections protect privacy
Decentralized operation reduces costs

License
MIT License