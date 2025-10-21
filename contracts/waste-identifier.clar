;; Waste Identifier Contract
;; Identify waste types and proper disposal methods

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u500))
(define-constant ERR_NOT_FOUND (err u501))
(define-constant ERR_INVALID_PARAMS (err u502))
(define-constant ERR_ALREADY_EXISTS (err u503))
(define-constant ERR_INSUFFICIENT_PERMISSIONS (err u504))
(define-constant ERR_INVALID_MATERIAL_TYPE (err u505))
(define-constant ERR_INVALID_COORDINATES (err u506))

;; Waste material categories
(define-constant MATERIAL_RECYCLABLE u1)
(define-constant MATERIAL_COMPOSTABLE u2)
(define-constant MATERIAL_HAZARDOUS u3)
(define-constant MATERIAL_ELECTRONIC u4)
(define-constant MATERIAL_TEXTILE u5)
(define-constant MATERIAL_GLASS u6)
(define-constant MATERIAL_METAL u7)
(define-constant MATERIAL_PLASTIC u8)
(define-constant MATERIAL_PAPER u9)
(define-constant MATERIAL_ORGANIC u10)

;; Disposal methods
(define-constant DISPOSAL_CURBSIDE_RECYCLING u1)
(define-constant DISPOSAL_DROP_OFF_CENTER u2)
(define-constant DISPOSAL_HAZMAT_FACILITY u3)
(define-constant DISPOSAL_COMPOSTING u4)
(define-constant DISPOSAL_LANDFILL u5)
(define-constant DISPOSAL_SPECIAL_COLLECTION u6)
(define-constant DISPOSAL_DONATION u7)
(define-constant DISPOSAL_RETURN_TO_RETAILER u8)

;; Environmental impact levels
(define-constant IMPACT_LOW u1)
(define-constant IMPACT_MODERATE u2)
(define-constant IMPACT_HIGH u3)
(define-constant IMPACT_SEVERE u4)

;; Data Variables
(define-data-var next-material-id uint u1)
(define-data-var next-product-id uint u1)
(define-data-var total-materials uint u0)
(define-data-var total-identifications uint u0)
(define-data-var contract-enabled bool true)

;; Material database for waste identification
(define-map materials
    uint ;; material-id
    {
        material-name: (string-ascii 100),
        material-type: uint,
        description: (string-ascii 300),
        disposal-methods: (list 5 uint), ;; List of disposal method constants
        environmental-impact: uint,
        decomposition-time: uint, ;; Years to decompose
        recyclable-content: uint, ;; Percentage recyclable
        contamination-risk: uint, ;; 1-5 scale
        special-instructions: (string-ascii 500),
        safety-warnings: (optional (string-ascii 200)),
        alternative-materials: (list 5 uint), ;; More sustainable alternatives
        carbon-footprint: uint, ;; CO2 equivalent in kg per kg of material
        added-by: principal,
        verification-status: bool,
        last-updated: uint,
        usage-frequency: uint ;; How often this material is identified
    }
)

;; Product-specific waste identification
(define-map products
    uint ;; product-id
    {
        product-name: (string-ascii 150),
        brand: (string-ascii 100),
        barcode: (optional (string-ascii 20)),
        packaging-materials: (list 10 uint), ;; List of material IDs
        product-category: (string-ascii 50),
        disposal-complexity: uint, ;; 1-5 scale
        disassembly-required: bool,
        disassembly-instructions: (optional (string-ascii 400)),
        reuse-potential: uint, ;; 1-5 scale
        donation-suitable: bool,
        hazardous-components: (list 5 uint), ;; Material IDs of hazardous parts
        size-category: (string-ascii 20), ;; "small", "medium", "large", "bulk"
        weight-category: (string-ascii 20), ;; "light", "medium", "heavy"
        registered-by: principal,
        verification-count: uint,
        last-verified: uint
    }
)

;; Disposal method details
(define-map disposal-methods
    uint ;; disposal-method-id
    {
        method-name: (string-ascii 100),
        method-description: (string-ascii 300),
        preparation-steps: (string-ascii 500),
        accepted-materials: (list 20 uint), ;; Material IDs
        rejected-materials: (list 10 uint), ;; Material IDs that contaminate
        cost-estimate: (optional uint), ;; Cost in cents
        environmental-benefit: uint, ;; 1-100 scale
        processing-time: uint, ;; Days to process
        availability: (string-ascii 50), ;; "universal", "limited", "rare"
        special-requirements: (optional (string-ascii 200)),
        seasonal-availability: bool,
        contact-required: bool ;; Whether appointment/contact needed
    }
)

;; User identification history and learning
(define-map user-identifications
    { user: principal, session-id: uint }
    {
        identified-items: (list 20 uint), ;; Material or product IDs
        identification-method: (string-ascii 30), ;; "manual", "barcode", "image", "description"
        accuracy-feedback: (optional uint), ;; 1-5 rating if user provided feedback
        disposal-actions-taken: (list 10 uint), ;; Which disposal methods were used
        session-timestamp: uint,
        location-context: (optional (string-ascii 100)),
        items-weight: (optional uint), ;; Total weight in grams
        environmental-impact-saved: uint, ;; Calculated impact reduction
        learning_notes: (optional (string-ascii 300))
    }
)

;; Material contamination and compatibility
(define-map contamination-rules
    { primary-material: uint, contaminant-material: uint }
    {
        contamination-severity: uint, ;; 1-5 scale
        impact-description: (string-ascii 200),
        prevention-methods: (string-ascii 300),
        cleaning-instructions: (optional (string-ascii 200)),
        acceptable-threshold: uint, ;; Percentage contamination acceptable
        affects-entire-batch: bool,
        recovery-possible: bool
    }
)

;; Sustainability metrics and tracking
(define-map sustainability-metrics
    principal ;; user address
    {
        total-items-identified: uint,
        correct-disposals: uint,
        waste-diverted-from-landfill: uint, ;; Weight in kg
        carbon-footprint-reduced: uint, ;; CO2 equivalent saved
        recycling-contamination-prevented: uint, ;; Times prevented contamination
        hazardous-waste-safely-disposed: uint,
        reuse-actions-taken: uint,
        donations-facilitated: uint,
        sustainability-score: uint, ;; 1-1000 scale
        environmental-impact-level: uint, ;; 1-5 scale
        learning_progress: uint, ;; 1-100 scale
        last-activity: uint
    }
)

;; Material identification confidence and accuracy
(define-map identification-confidence
    uint ;; material-id
    {
        total-identifications: uint,
        correct-identifications: uint,
        confidence-score: uint, ;; 1-100 percentage
        common-misidentifications: (list 5 uint), ;; Material IDs often confused with
        identification-tips: (string-ascii 400),
        visual-characteristics: (string-ascii 300),
        texture-properties: (optional (string-ascii 150)),
        weight-density: (optional uint), ;; Grams per cubic cm
        sound_test: (optional (string-ascii 100)), ;; Sound when tapped/dropped
        chemical_indicators: (optional (string-ascii 150)) ;; Simple tests to identify
    }
)

;; Private Functions

;; Calculate environmental impact score
(define-private (calculate-impact-score (disposal-method uint) (material-type uint) (quantity uint))
    (let 
        (
            (base-impact (if (is-eq disposal-method DISPOSAL_LANDFILL) u100
                        (if (is-eq disposal-method DISPOSAL_CURBSIDE_RECYCLING) u20
                        (if (is-eq disposal-method DISPOSAL_COMPOSTING) u10 u50))))
            (material-modifier (if (is-eq material-type MATERIAL_HAZARDOUS) u200
                              (if (is-eq material-type MATERIAL_PLASTIC) u150
                              (if (is-eq material-type MATERIAL_ORGANIC) u50 u100))))
            (quantity-factor (* quantity u1)) ;; Linear scaling with quantity
        )
        (/ (* base-impact material-modifier quantity-factor) u10000) ;; Normalize
    )
)

;; Validate material type
(define-private (valid-material-type (material-type uint))
    (and (>= material-type u1) (<= material-type u10))
)

;; Check if disposal method is appropriate for material
(define-private (method-appropriate-for-material (method-id uint) (material-id uint))
    ;; Simplified check - would normally query disposal-methods map
    (match (map-get? materials material-id)
        material (is-some (index-of (get disposal-methods material) method-id))
        false
    )
)

;; Calculate disposal complexity score
(define-private (calculate-complexity-score (materials-list (list 10 uint)))
    ;; Simplified complexity calculation based on number of materials
    (let 
        (
            (material-count (len materials-list))
            (base-complexity (* material-count u20))
        )
        (if (> base-complexity u100) u100 base-complexity)
    )
)

;; Public Functions

;; Register new waste material in database
(define-public (register-material
    (material-name (string-ascii 100))
    (material-type uint)
    (description (string-ascii 300))
    (disposal-method-list (list 5 uint))
    (environmental-impact uint)
    (decomposition-time uint)
    (recyclable-content uint)
    (contamination-risk uint)
    (special-instructions (string-ascii 500))
    (safety-warnings (optional (string-ascii 200)))
    (carbon-footprint uint)
)
    (let 
        (
            (material-id (var-get next-material-id))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len material-name) u0) ERR_INVALID_PARAMS)
        (asserts! (valid-material-type material-type) ERR_INVALID_MATERIAL_TYPE)
        (asserts! (and (>= environmental-impact u1) (<= environmental-impact u4)) ERR_INVALID_PARAMS)
        (asserts! (<= recyclable-content u100) ERR_INVALID_PARAMS)
        (asserts! (and (>= contamination-risk u1) (<= contamination-risk u5)) ERR_INVALID_PARAMS)
        
        (map-set materials material-id {
            material-name: material-name,
            material-type: material-type,
            description: description,
            disposal-methods: disposal-method-list,
            environmental-impact: environmental-impact,
            decomposition-time: decomposition-time,
            recyclable-content: recyclable-content,
            contamination-risk: contamination-risk,
            special-instructions: special-instructions,
            safety-warnings: safety-warnings,
            alternative-materials: (list),
            carbon-footprint: carbon-footprint,
            added-by: tx-sender,
            verification-status: false,
            last-updated: stacks-block-height,
            usage-frequency: u0
        })
        
        (var-set next-material-id (+ material-id u1))
        (var-set total-materials (+ (var-get total-materials) u1))
        
        (ok material-id)
    )
)

;; Register product with packaging materials
(define-public (register-product
    (product-name (string-ascii 150))
    (brand (string-ascii 100))
    (barcode (optional (string-ascii 20)))
    (packaging-materials (list 10 uint))
    (product-category (string-ascii 50))
    (disassembly-required bool)
    (disassembly-instructions (optional (string-ascii 400)))
    (reuse-potential uint)
    (donation-suitable bool)
    (hazardous-components (list 5 uint))
    (size-category (string-ascii 20))
    (weight-category (string-ascii 20))
)
    (let 
        (
            (product-id (var-get next-product-id))
            (complexity (calculate-complexity-score packaging-materials))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len product-name) u0) ERR_INVALID_PARAMS)
        (asserts! (> (len packaging-materials) u0) ERR_INVALID_PARAMS)
        (asserts! (and (>= reuse-potential u1) (<= reuse-potential u5)) ERR_INVALID_PARAMS)
        
        (map-set products product-id {
            product-name: product-name,
            brand: brand,
            barcode: barcode,
            packaging-materials: packaging-materials,
            product-category: product-category,
            disposal-complexity: complexity,
            disassembly-required: disassembly-required,
            disassembly-instructions: disassembly-instructions,
            reuse-potential: reuse-potential,
            donation-suitable: donation-suitable,
            hazardous-components: hazardous-components,
            size-category: size-category,
            weight-category: weight-category,
            registered-by: tx-sender,
            verification-count: u0,
            last-verified: stacks-block-height
        })
        
        (var-set next-product-id (+ product-id u1))
        
        (ok product-id)
    )
)

;; Identify waste and get disposal recommendations
(define-public (identify-waste
    (session-id uint)
    (item-identifiers (list 20 uint)) ;; Material or product IDs
    (identification-method (string-ascii 30))
    (estimated-weight (optional uint))
    (location-context (optional (string-ascii 100)))
)
    (let 
        (
            (total-impact (* (len item-identifiers) u10)) ;; Simplified impact calculation
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len item-identifiers) u0) ERR_INVALID_PARAMS)
        
        ;; Record identification session
        (map-set user-identifications { user: tx-sender, session-id: session-id } {
            identified-items: item-identifiers,
            identification-method: identification-method,
            accuracy-feedback: none,
            disposal-actions-taken: (list),
            session-timestamp: stacks-block-height,
            location-context: location-context,
            items-weight: estimated-weight,
            environmental-impact-saved: total-impact,
            learning_notes: none
        })
        
        ;; Update user sustainability metrics
        (update-user-sustainability tx-sender (len item-identifiers) total-impact)
        
        (var-set total-identifications (+ (var-get total-identifications) u1))
        
        (ok {
            session-id: session-id,
            items-identified: (len item-identifiers),
            environmental-impact: total-impact,
            recommended-actions: (list DISPOSAL_CURBSIDE_RECYCLING DISPOSAL_COMPOSTING)
        })
    )
)

;; Update user sustainability metrics
(define-private (update-user-sustainability (user principal) (items-count uint) (impact-saved uint))
    (let 
        (
            (current-metrics (default-to {
                total-items-identified: u0,
                correct-disposals: u0,
                waste-diverted-from-landfill: u0,
                carbon-footprint-reduced: u0,
                recycling-contamination-prevented: u0,
                hazardous-waste-safely-disposed: u0,
                reuse-actions-taken: u0,
                donations-facilitated: u0,
                sustainability-score: u0,
                environmental-impact-level: u1,
                learning_progress: u0,
                last-activity: u0
            } (map-get? sustainability-metrics user)))
            (new-total-items (+ (get total-items-identified current-metrics) items-count))
            (new-impact-saved (+ (get carbon-footprint-reduced current-metrics) impact-saved))
            (new-score (+ (get sustainability-score current-metrics) (* items-count u10)))
        )
        (map-set sustainability-metrics user 
            (merge current-metrics {
                total-items-identified: new-total-items,
                carbon-footprint-reduced: new-impact-saved,
                sustainability-score: new-score,
                last-activity: stacks-block-height
            })
        )
    )
)

;; Submit feedback on identification accuracy
(define-public (submit-identification-feedback
    (session-id uint)
    (accuracy-rating uint)
    (disposal-actions-taken (list 10 uint))
    (learning-notes (optional (string-ascii 300)))
)
    (let 
        (
            (session (unwrap! (map-get? user-identifications { user: tx-sender, session-id: session-id }) ERR_NOT_FOUND))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (and (>= accuracy-rating u1) (<= accuracy-rating u5)) ERR_INVALID_PARAMS)
        
        (map-set user-identifications { user: tx-sender, session-id: session-id }
            (merge session {
                accuracy-feedback: (some accuracy-rating),
                disposal-actions-taken: disposal-actions-taken,
                learning_notes: learning-notes
            })
        )
        
        (ok true)
    )
)

;; Add disposal method information
(define-public (add-disposal-method
    (method-name (string-ascii 100))
    (method-description (string-ascii 300))
    (preparation-steps (string-ascii 500))
    (accepted-materials (list 20 uint))
    (environmental-benefit uint)
    (processing-time uint)
    (availability (string-ascii 50))
    (contact-required bool)
)
    (let 
        (
            (method-id (var-get next-material-id)) ;; Reusing counter
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len method-name) u0) ERR_INVALID_PARAMS)
        (asserts! (and (>= environmental-benefit u1) (<= environmental-benefit u100)) ERR_INVALID_PARAMS)
        
        (map-set disposal-methods method-id {
            method-name: method-name,
            method-description: method-description,
            preparation-steps: preparation-steps,
            accepted-materials: accepted-materials,
            rejected-materials: (list), ;; Default empty
            cost-estimate: none,
            environmental-benefit: environmental-benefit,
            processing-time: processing-time,
            availability: availability,
            special-requirements: none,
            seasonal-availability: false,
            contact-required: contact-required
        })
        
        (ok method-id)
    )
)

;; Report contamination issue
(define-public (report-contamination
    (primary-material-id uint)
    (contaminant-material-id uint)
    (severity uint)
    (impact-description (string-ascii 200))
    (prevention-methods (string-ascii 300))
)
    (let 
        (
            (primary-material (unwrap! (map-get? materials primary-material-id) ERR_NOT_FOUND))
            (contaminant-material (unwrap! (map-get? materials contaminant-material-id) ERR_NOT_FOUND))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (and (>= severity u1) (<= severity u5)) ERR_INVALID_PARAMS)
        (asserts! (not (is-eq primary-material-id contaminant-material-id)) ERR_INVALID_PARAMS)
        
        (map-set contamination-rules { primary-material: primary-material-id, contaminant-material: contaminant-material-id } {
            contamination-severity: severity,
            impact-description: impact-description,
            prevention-methods: prevention-methods,
            cleaning-instructions: none,
            acceptable-threshold: u0, ;; No contamination acceptable by default
            affects-entire-batch: (>= severity u4),
            recovery-possible: (<= severity u3)
        })
        
        (ok true)
    )
)

;; Read-Only Functions

;; Get material information
(define-read-only (get-material (material-id uint))
    (map-get? materials material-id)
)

;; Get product information
(define-read-only (get-product (product-id uint))
    (map-get? products product-id)
)

;; Get disposal method information
(define-read-only (get-disposal-method (method-id uint))
    (map-get? disposal-methods method-id)
)

;; Get user identification session
(define-read-only (get-identification-session (user principal) (session-id uint))
    (map-get? user-identifications { user: user, session-id: session-id })
)

;; Get user sustainability metrics
(define-read-only (get-user-sustainability (user principal))
    (map-get? sustainability-metrics user)
)

;; Get materials by type
(define-read-only (get-materials-by-type (material-type uint))
    ;; Simplified - would normally filter all materials by type
    (list u1 u2 u3) ;; Example material IDs
)

;; Get contamination rules
(define-read-only (get-contamination-rule (primary-material uint) (contaminant-material uint))
    (map-get? contamination-rules { primary-material: primary-material, contaminant-material: contaminant-material })
)

;; Check if material is recyclable
(define-read-only (is-recyclable (material-id uint))
    (match (map-get? materials material-id)
        material (or (is-eq (get material-type material) MATERIAL_RECYCLABLE)
                     (> (get recyclable-content material) u0))
        false
    )
)

;; Get recommended disposal methods for material
(define-read-only (get-recommended-disposal (material-id uint))
    (match (map-get? materials material-id)
        material (get disposal-methods material)
        (list)
    )
)

;; Get contract statistics
(define-read-only (get-identifier-stats)
    {
        total-materials: (var-get total-materials),
        total-identifications: (var-get total-identifications),
        next-material-id: (var-get next-material-id),
        contract-enabled: (var-get contract-enabled)
    }
)
