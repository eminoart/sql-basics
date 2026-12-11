# ch09 AI 검수 상자: 실제 AI 응답 원문

- 받은 날: 2026-12-10 (UTC 2026-12-10T06:22)
- 응답에 CREATE TABLE이 있으면 실행하지 않고 원문만 둔다(DDL은 11장). 이번 두 응답에는 SQL 코드가 없다(표 설계만)
- 프롬프트(본문 상자와 같음):

```prompt
다음 한 장짜리 주문 대장 표를 제3정규형으로 나눠 줘.
테이블: order_sheet(order_id, order_date, status, customer_id, customer_name, grade, product_id, product_name, category, price, quantity, unit_price)
```

## OpenAI — 모델 `gpt-6.2-sol`

`price`는 **상품의 현재 기준 가격**, `unit_price`는 **주문 당시 실제 적용된 단가**라고 가정하면, `order_sheet`를 다음 4개 테이블로 나눌 수 있습니다.

| 테이블 | 컬럼 | 기본 키(PK) | 외래 키(FK) |
|---|---|---|---|
| `customers` | `customer_id`, `customer_name`, `grade` | `customer_id` | — |
| `products` | `product_id`, `product_name`, `category`, `price` | `product_id` | — |
| `orders` | `order_id`, `order_date`, `status`, `customer_id` | `order_id` | `customer_id → customers.customer_id` |
| `order_items` | `order_id`, `product_id`, `quantity`, `unit_price` | `(order_id, product_id)` | `order_id → orders.order_id`, `product_id → products.product_id` |

**제3정규형으로 나뉘는 이유:** 주문일과 상태는 `order_id`에, 고객명과 등급은 `customer_id`에, 상품명·카테고리·기준 가격은 `product_id`에 종속됩니다. 반면 수량과 적용 단가는 특정 주문의 특정 상품에 대한 값이므로 `order_items`에 둡니다. 이렇게 하면 상품의 기준 가격이 바뀌어도 과거 주문의 적용 단가는 그대로 유지됩니다.

위 복합 키는 **한 주문에 같은 상품이 한 줄만 나온다**는 전제입니다. 같은 상품을 여러 줄에 담을 수 있다면 `order_items`에 `line_no`를 추가하고, 기본 키를 `(order_id, line_no)`로 바꾸면 됩니다.

## Google Gemini — 모델 `gemini-3.8-flash`

주어진 `order_sheet` 테이블은 복합 기본키 `(order_id, product_id)`를 가지는 구조입니다. 이를 **제3정규형(3NF)**으로 분해하는 과정과 최종 결과는 다음과 같습니다.

---

### 정규화 단계 요약

1. **제1정규형(1NF) 상태 가정**: 모든 속성이 원자값을 가짐 (기본키: `order_id` + `product_id`)
2. **제2정규형(2NF) 달성 (부분 함수 종속 제거)**:
   * 기본키의 일부분에 종속되는 속성들을 분리합니다.
   * `order_id`에 종속: `order_date`, `status`, `customer_id`, `customer_name`, `grade`
   * `product_id`에 종속: `product_name`, `category`, `price`
   * `(order_id, product_id)` 둘 다에 종속: `quantity`, `unit_price`
3. **제3정규형(3NF) 달성 (이행적 함수 종속 제거)**:
   * $X \rightarrow Y \rightarrow Z$ 형태의 종속 관계를 분리합니다.
   * 주문 테이블에서 `order_id` $\rightarrow$ `customer_id` $\rightarrow$ (`customer_name`, `grade`) 종속이 존재하므로 **고객 정보**를 별도 테이블로 분리합니다.

---

### 제3정규형(3NF) 결과 테이블

총 **4개의 테이블**로 분해됩니다.

#### 1. 고객 (Customer)
고객 고유 정보를 관리합니다.
* **customer_id (PK)**: 고객 ID
* customer_name: 고객명
* grade: 고객 등급

#### 2. 상품 (Product)
상품의 기준 마스터 정보를 관리합니다.
* **product_id (PK)**: 상품 ID
* product_name: 상품명
* category: 카테고리
* price: 상품 기본 단가

#### 3. 주문 (Orders)
주문 한 건의 기본 정보를 관리합니다.
* **order_id (PK)**: 주문 ID
* order_date: 주문 일자
* status: 주문 상태
* *customer_id (FK)*: 주문한 고객 ID

#### 4. 주문 상세 (Order_Detail)
주문에 포함된 상품별 수량 및 실제 판매 단가를 관리합니다.
* **order_id (PK, FK)**: 주문 ID
* **product_id (PK, FK)**: 상품 ID
* quantity: 주문 수량
* unit_price: 실제 구매 단가 (할인 적용 등 주문 시점의 판매가 보존)

---

### ERD 관계 요약
* **고객(Customer)** `1` : `N` **주문(Orders)**
* **주문(Orders)** `1` : `N` **주문 상세(Order_Detail)**
* **상품(Product)** `1` : `N` **주문 상세(Order_Detail)**
