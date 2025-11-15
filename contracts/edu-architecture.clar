(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PROJECT_NOT_FOUND (err u101))

(define-data-var admin principal tx-sender)

(define-map projects
  uint
  {
    client: principal,
    school-name: (string-ascii 64),
    location: (string-ascii 64),
    scope: (string-ascii 32)
  })

(define-data-var next-project-id uint u1)

(define-map design-elements
  uint
  {
    project-id: uint,
    element-type: (string-ascii 32),
    description: (string-utf8 256),
    sustainability-score: uint
  })

(define-data-var next-element-id uint u1)

(define-map space-plans
  {
    project-id: uint,
    space-code: (string-ascii 32)
  }
  {
    area-sqft: uint,
    capacity: uint
  })

(define-map technology-integrations
  uint
  {
    project-id: uint,
    system-name: (string-ascii 64),
    vendor: (string-ascii 64)
  })

(define-data-var next-tech-id uint u1)

(define-read-only (get-admin)
  (ok (var-get admin)))

(define-private (only-admin)
  (if (is-eq tx-sender (var-get admin))
      (ok true)
      ERR_UNAUTHORIZED))

(define-public (set-admin (new-admin principal))
  (begin
    (try! (only-admin))
    (var-set admin new-admin)
    (ok true)))

(define-public (register-project
    (client principal)
    (school-name (string-ascii 64))
    (location (string-ascii 64))
    (scope (string-ascii 32)))
  (begin
    (try! (only-admin))
    (let ((id (var-get next-project-id)))
      (begin
        (map-set projects
          id
          {
            client: client,
            school-name: school-name,
            location: location,
            scope: scope
          })
        (var-set next-project-id (+ id u1))
        (ok id)))))

(define-read-only (get-project (id uint))
  (map-get? projects id))

(define-public (add-design-element
    (project-id uint)
    (element-type (string-ascii 32))
    (description (string-utf8 256))
    (sustainability-score uint))
  (begin
    (try! (only-admin))
    (match (map-get? projects project-id)
      proj
        (let ((id (var-get next-element-id)))
          (begin
            (map-set design-elements
              id
              {
                project-id: project-id,
                element-type: element-type,
                description: description,
                sustainability-score: sustainability-score
              })
            (var-set next-element-id (+ id u1))
            (ok id)))
      ERR_PROJECT_NOT_FOUND)))

(define-read-only (get-design-element (id uint))
  (map-get? design-elements id))

(define-public (define-space-plan
    (project-id uint)
    (space-code (string-ascii 32))
    (area-sqft uint)
    (capacity uint))
  (begin
    (try! (only-admin))
    (match (map-get? projects project-id)
      proj
        (begin
          (map-set space-plans
            { project-id: project-id, space-code: space-code }
            {
              area-sqft: area-sqft,
              capacity: capacity
            })
          (ok true))
      ERR_PROJECT_NOT_FOUND)))

(define-read-only (get-space-plan
    (project-id uint)
    (space-code (string-ascii 32)))
  (map-get? space-plans { project-id: project-id, space-code: space-code }))

(define-public (register-tech-integration
    (project-id uint)
    (system-name (string-ascii 64))
    (vendor (string-ascii 64)))
  (begin
    (try! (only-admin))
    (match (map-get? projects project-id)
      proj
        (let ((id (var-get next-tech-id)))
          (begin
            (map-set technology-integrations
              id
              {
                project-id: project-id,
                system-name: system-name,
                vendor: vendor
              })
            (var-set next-tech-id (+ id u1))
            (ok id)))
      ERR_PROJECT_NOT_FOUND)))

(define-read-only (get-tech-integration (id uint))
  (map-get? technology-integrations id))

