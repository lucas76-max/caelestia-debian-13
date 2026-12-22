#include "quarantine.hpp"

#include <qjsonobject.h>

namespace caelestia::settings {

void ObjectQuarantine::insert(const QString& key, const QJsonValue& value) {
    m_quarantine.insert(key, value);
}

bool ObjectQuarantine::remove(const QString& key) {
    return m_quarantine.remove(key);
}

bool ObjectQuarantine::isEmpty() const {
    return m_quarantine.isEmpty();
}

QJsonValue ObjectQuarantine::apply(const QJsonValue& json) const {
    auto result = json.toObject();
    for (auto it = m_quarantine.begin(); it != m_quarantine.end(); ++it)
        if (!result.contains(it.key()))
            result.insert(it.key(), it.value());
    return result;
}

} // namespace caelestia::settings
