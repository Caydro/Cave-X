<?php

namespace App\Notifications;

use App\Models\Order;
use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Notification;

class OrderStatusUpdatedNotification extends Notification
{
    use Queueable;

    public function __construct(
        public Order $order,
        public string $title,
        public string $body,
        public string $icon = 'local_shipping',
    ) {}

    public function via(object $notifiable): array
    {
        return ['database'];
    }

    public function toArray(object $notifiable): array
    {
        return [
            'title' => $this->title,
            'body' => $this->body,
            'order_number' => $this->order->order_number,
            'order_uuid' => $this->order->uuid,
            'status' => $this->order->status,
            'icon' => $this->icon,
            'action_url' => "/orders/{$this->order->order_number}",
        ];
    }
}
